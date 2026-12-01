import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/import/field_mapping.dart';
import 'package:word_monster/application/import/import_deck_service.dart';
import 'package:word_monster/application/ports/infrastructure_exception.dart';
import 'package:word_monster/application/ports/media_store.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/anki/apkg_archive_reader.dart';
import 'package:word_monster/infrastructure/events/in_process_event_bus.dart';
import 'package:word_monster/infrastructure/media/file_media_store.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_unit_of_work.dart';

import '../../helpers/apkg_builder.dart';
import '../../helpers/card_fixtures.dart';
import '../../helpers/test_doubles.dart';

/// MediaStore that can simulate a full disk.
final class FlakyMediaStore implements MediaStore {
	FlakyMediaStore(this._inner);

	final FileMediaStore _inner;
	bool failWithStorageFull = false;

	@override
	Future<AudioRef> saveAudio({
		required DeckId deckId,
		required CardId cardId,
		required String sourcePath,
		required String originalFileName,
	}) {
		if (failWithStorageFull) {
			throw const StorageFullException('disk full');
		}
		return _inner.saveAudio(deckId: deckId, cardId: cardId, sourcePath: sourcePath, originalFileName: originalFileName);
	}

	@override
	Future<void> deleteAudio(List<AudioRef> refs) => _inner.deleteAudio(refs);

	@override
	Future<void> deleteByDeck(DeckId deckId) => _inner.deleteByDeck(deckId);

	@override
	String resolvePath(AudioRef ref) => _inner.resolvePath(ref);
}

void main() {
	const vocab = {
		'Vocab': ['word', 'definition', 'audio'],
		'Cloze': ['Text', 'Extra'],
	};
	final mapping = FieldMapping(noteTypeName: 'Vocab', headwordIndex: 0, meaningIndex: 1, audioIndex: 2);

	late Directory workDir;
	late ApkgBuilder builder;
	late AppDatabase db;
	late DriftDeckRepository decks;
	late DriftCardRepository cards;
	late FlakyMediaStore media;
	late InProcessEventBus eventBus;
	late ImportDeckService service;

	setUp(() async {
		workDir = await Directory.systemTemp.createTemp('word_monster_import_');
		builder = ApkgBuilder(workDir);
		db = newTestDatabase();
		decks = DriftDeckRepository(db);
		cards = DriftCardRepository(db);
		media = FlakyMediaStore(FileMediaStore('${workDir.path}/app'));
		eventBus = InProcessEventBus();
		service = ImportDeckService(
			reader: ApkgArchiveReader(tempRootPath: workDir.path),
			decks: decks,
			cards: cards,
			media: media,
			unitOfWork: DriftUnitOfWork(db),
			eventBus: eventBus,
			ids: SequentialIdGenerator(),
			clock: FixedClock(DateTime(2026, 12, 1, 10)),
		);
	});

	tearDown(() async {
		await db.close();
		await workDir.delete(recursive: true);
	});

	Future<File> buildDeck(List<TestNote> notes, {Map<String, List<int>> media = const {}}) =>
		builder.build(noteTypes: vocab, notes: notes, media: media, deckName: 'GRE');

	group('previewApkg', () {
		test('lists note types, samples and a suggested mapping without writing', () async {
			// Arrange
			final file = await buildDeck([
				for (var i = 1; i <= 5; i++) TestNote(i, 'Vocab', ['w$i', 'm$i', '']),
				const TestNote(6, 'Cloze', ['{{c1::x}}', '']),
			]);

			// Act
			final preview = await service.previewApkg(file.path);

			// Assert
			expect(preview.deckName, 'GRE');
			expect(preview.noteCount, 6);
			expect(preview.noteTypes.map((t) => t.name), ['Vocab', 'Cloze']);
			expect(preview.samples, hasLength(ImportDeckService.sampleCount));
			expect(preview.suggestedMapping!.meaningIndex, 1);
			expect(await decks.findAll(), hasLength(seededDeckIds.length));
		});
	});

	group('importApkg', () {
		test('creates a deck named after the package, imports cards with audio and raises ImportCompleted', () async {
			// Arrange
			final file = await buildDeck(
				[
					const TestNote(1, 'Vocab', ['abandon', '放弃', '[sound:abandon.mp3]']),
					const TestNote(2, 'Vocab', ['abate', '减轻', '']),
				],
				media: {'abandon.mp3': List<int>.filled(512, 3)},
			);
			final handler = RecordingHandler<ImportCompleted>();
			eventBus.subscribe(handler);

			// Act
			final report = await service.importApkg(ImportApkgCommand(filePath: file.path, mapping: mapping));

			// Assert
			expect(report.imported, 2);
			expect(report.total, 2);
			final deck = (await decks.findAll()).last;
			expect(deck.name, 'GRE');
			expect(deck.source, DeckSource.ankiImport);
			final imported = await cards.findNew(deck.id, 10);
			final abandon = imported.firstWhere((c) => c.content.headword == 'abandon');
			expect(File(media.resolvePath(abandon.content.audioRef!)).lengthSync(), 512);
			expect(imported.firstWhere((c) => c.content.headword == 'abate').content.audioRef, isNull);
			expect(handler.received.single.deckId, deck.id);
		});

		test('records other note types and invalid notes as failures', () async {
			// Arrange
			final file = await buildDeck([
				const TestNote(1, 'Vocab', ['ok', '好', '']),
				const TestNote(2, 'Cloze', ['{{c1::x}}', '']),
				const TestNote(3, 'Vocab', ['extort', '', '']),
			]);

			// Act
			final report = await service.importApkg(ImportApkgCommand(filePath: file.path, mapping: mapping));

			// Assert
			expect(report.imported, 1);
			expect(report.failed, 2);
			expect(report.errors.map((e) => e.noteId), [2, 3]);
			expect(report.errors.map((e) => e.kind), [ImportFailureKind.unsupportedNoteType, ImportFailureKind.invalidContent]);
		});

		test('skips duplicates in the deck and within the package (case-insensitive)', () async {
			// Arrange
			await cards.save(newTestCard(id: 'existing', headword: 'Abandon'));
			final file = await buildDeck([
				const TestNote(1, 'Vocab', ['abandon', '放弃', '']),
				const TestNote(2, 'Vocab', ['abate', '减轻', '']),
				const TestNote(3, 'Vocab', ['ABATE', '减轻2', '']),
			]);

			// Act
			final report = await service.importApkg(
				ImportApkgCommand(filePath: file.path, mapping: mapping, targetDeckId: testDeckId),
			);

			// Assert
			expect(report.imported, 1);
			expect(report.skipped, 2);
			expect((await cards.findById(const CardId('existing')))!.content.headword, 'Abandon');
		});

		test('overwrite replaces content but keeps the learning progress', () async {
			// Arrange
			final dueAt = DateTime(2026, 12, 20);
			await cards.save(reviewTestCard(id: 'existing', dueAt: dueAt));
			final file = await buildDeck([const TestNote(1, 'Vocab', ['monster', '新釋義', ''])]);

			// Act
			final report = await service.importApkg(ImportApkgCommand(
				filePath: file.path,
				mapping: mapping,
				targetDeckId: testDeckId,
				duplicatePolicy: DuplicatePolicy.overwrite,
			));

			// Assert
			expect(report.imported, 1);
			final card = (await cards.findById(const CardId('existing')))!;
			expect(card.content.meaningZh, '新釋義');
			expect(card.state, CardState.review);
			expect(card.dueAt, dueAt);
		});

		test('refuses to import into a built-in deck', () async {
			// Arrange
			await decks.save(Deck.createBuiltIn(id: const DeckId('builtin'), name: 'TOEIC', version: '1'));
			final file = await buildDeck([const TestNote(1, 'Vocab', ['ok', '好', ''])]);

			// Act
			final attempt = service.importApkg(
				ImportApkgCommand(filePath: file.path, mapping: mapping, targetDeckId: const DeckId('builtin')),
			);

			// Assert
			await expectLater(attempt, throwsA(isA<DeckNotEditableException>()));
			expect(await cards.findNew(const DeckId('builtin'), 10), isEmpty);
		});

		test('throws DeckNotFoundException for an unknown target deck', () async {
			// Arrange
			final file = await buildDeck([const TestNote(1, 'Vocab', ['ok', '好', ''])]);

			// Act & Assert
			await expectLater(
				service.importApkg(ImportApkgCommand(filePath: file.path, mapping: mapping, targetDeckId: const DeckId('nope'))),
				throwsA(isA<DeckNotFoundException>()),
			);
		});

		test('rolls back the deck, cards and copied audio when the import fails', () async {
			// Arrange
			final file = await buildDeck(
				[const TestNote(1, 'Vocab', ['abandon', '放弃', '[sound:abandon.mp3]'])],
				media: {'abandon.mp3': List<int>.filled(64, 1)},
			);
			eventBus.subscribe(RecordingHandler<ImportCompleted>(failWith: StateError('handler failed')));

			// Act
			final attempt = service.importApkg(ImportApkgCommand(filePath: file.path, mapping: mapping));

			// Assert
			await expectLater(attempt, throwsStateError);
			expect(await decks.findAll(), hasLength(seededDeckIds.length));
			final mediaDir = Directory('${workDir.path}/app/media');
			final leftovers = mediaDir.existsSync() ? mediaDir.listSync(recursive: true).whereType<File>() : const <File>[];
			expect(leftovers, isEmpty);
		});

		test('aborts the whole import when the device runs out of storage', () async {
			// Arrange
			final file = await buildDeck(
				[const TestNote(1, 'Vocab', ['abandon', '放弃', '[sound:abandon.mp3]'])],
				media: {'abandon.mp3': List<int>.filled(64, 1)},
			);
			media.failWithStorageFull = true;

			// Act & Assert
			await expectLater(
				service.importApkg(ImportApkgCommand(filePath: file.path, mapping: mapping)),
				throwsA(isA<StorageFullException>()),
			);
			expect(await decks.findAll(), hasLength(seededDeckIds.length));
		});

		test('rejects a command with both a target deck and a new deck name', () {
			// Arrange & Act & Assert
			expect(
				() => ImportApkgCommand(filePath: 'x', mapping: mapping, targetDeckId: testDeckId, newDeckName: 'New'),
				throwsArgumentError,
			);
		});
	});
}
