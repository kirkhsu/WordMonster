@Tags(['integration'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/import/anki_note_mapper.dart';
import 'package:word_monster/application/import/import_deck_service.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/anki/apkg_archive_reader.dart';
import 'package:word_monster/infrastructure/events/in_process_event_bus.dart';
import 'package:word_monster/infrastructure/ids/random_id_generator.dart';
import 'package:word_monster/infrastructure/media/file_media_store.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_unit_of_work.dart';

import '../helpers/test_doubles.dart';

/// End-to-end import of the real GRE deck (apkgs/GRE.apkg, legacy format,
/// 7,512 notes, Simplified Chinese field names, mp3 audio).
/// The file is third-party content and is not committed; the test is skipped
/// when it is absent.
void main() {
	const packagePath = 'apkgs/GRE.apkg';
	final skip = File(packagePath).existsSync() ? false : 'apkgs/GRE.apkg not found';

	late Directory workDir;
	late AppDatabase db;
	late ImportDeckService service;
	late DriftCardRepository cards;
	late DriftDeckRepository decks;
	late FileMediaStore media;

	setUp(() async {
		workDir = await Directory.systemTemp.createTemp('word_monster_gre_');
		db = newTestDatabase(seedDecks: false);
		cards = DriftCardRepository(db);
		decks = DriftDeckRepository(db);
		media = FileMediaStore(workDir.path);
		service = ImportDeckService(
			reader: ApkgArchiveReader(tempRootPath: workDir.path),
			decks: decks,
			cards: cards,
			media: media,
			unitOfWork: DriftUnitOfWork(db),
			eventBus: InProcessEventBus(),
			ids: RandomIdGenerator(),
			clock: FixedClock(DateTime(2026, 12, 1, 10)),
		);
	});

	tearDown(() async {
		await db.close();
		await workDir.delete(recursive: true);
	});

	test('preview detects the note type and suggests the Chinese field mapping', () async {
		// Arrange & Act
		final preview = await service.previewApkg(packagePath);

		// Assert
		expect(preview.deckName, '极品GRE红宝书');
		expect(preview.noteCount, 7512);
		expect(preview.noteTypes.single.name, '红宝书');
		final mapping = preview.suggestedMapping!;
		expect(preview.fieldNames[mapping.headwordIndex], '单词');
		expect(preview.fieldNames[mapping.meaningIndex], '解释');
		expect(preview.fieldNames[mapping.phoneticIndex!], '音标');
		expect(preview.fieldNames[mapping.audioIndex!], 'Audio');

		final first = const AnkiNoteMapper().map(preview.samples.first, mapping);
		expect(first.content!.headword, 'abandon');
		expect(first.content!.meaningZh, 'v./n.放弃；放纵');
		expect(first.content!.phonetic, "[ə'bændən]");
		expect(first.audioFileName, 'abandon.mp3');
	}, skip: skip);

	test('imports every note with audio within the NFR-02 time budget, and re-import skips duplicates', () async {
		// Arrange
		final preview = await service.previewApkg(packagePath);
		final stopwatch = Stopwatch()..start();

		// Act
		final report = await service.importApkg(
			ImportApkgCommand(filePath: packagePath, mapping: preview.suggestedMapping!),
		);
		stopwatch.stop();

		// Assert
		// ignore: avoid_print
		print('GRE import: imported=${report.imported} skipped=${report.skipped} '
			'failed=${report.failed} in ${stopwatch.elapsedMilliseconds} ms; '
			'errors=${report.errors.take(5).map((e) => e.reason).toList()}');
		expect(report.total, 7512);
		// Known source-data defect: in note "extort" the meaning was typed into
		// the phonetic field, leaving 解释 empty. It must be reported, not imported.
		expect(report.failed, 1);
		expect(report.errors.single.kind, ImportFailureKind.invalidContent);
		expect(report.errors.single.reason, 'meaningZh must not be blank');

		final deck = (await decks.findAll()).single;
		expect(deck.name, '极品GRE红宝书');
		expect(deck.source, DeckSource.ankiImport);
		final stored = await cards.findNew(deck.id, 10000);
		expect(stored, hasLength(report.imported));

		final abandon = stored.firstWhere((card) => card.content.headword == 'abandon');
		final audioFile = File(media.resolvePath(abandon.content.audioRef!));
		expect(audioFile.existsSync(), isTrue);
		expect(audioFile.lengthSync(), greaterThan(1000));

		final audioCount = stored.where((card) => card.content.audioRef != null).length;
		// ignore: avoid_print
		print('GRE import: cards with audio=$audioCount / ${stored.length}');
		expect(audioCount, greaterThan(stored.length * 0.95));
		expect(stopwatch.elapsed, lessThan(const Duration(seconds: 15)));

		// Act: import the same package into the same deck again (BR-10, skip policy)
		final again = await service.importApkg(ImportApkgCommand(
			filePath: packagePath,
			mapping: preview.suggestedMapping!,
			targetDeckId: deck.id,
		));

		// Assert
		expect(again.imported, 0);
		expect(again.skipped, report.imported + report.skipped);
		expect(await cards.findNew(deck.id, 10000), hasLength(report.imported));
	}, skip: skip, timeout: const Timeout(Duration(minutes: 3)));
}
