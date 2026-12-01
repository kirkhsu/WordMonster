import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/deck/deck_service.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/media/file_media_store.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_review_log_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_unit_of_work.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/test_doubles.dart';

void main() {
	late Directory workDir;
	late AppDatabase db;
	late DriftDeckRepository decks;
	late DriftCardRepository cards;
	late FileMediaStore media;
	late DeckService service;

	setUp(() async {
		workDir = await Directory.systemTemp.createTemp('word_monster_deck_');
		db = newTestDatabase();
		decks = DriftDeckRepository(db);
		cards = DriftCardRepository(db);
		media = FileMediaStore(workDir.path);
		service = DeckService(
			decks: decks,
			cards: cards,
			media: media,
			unitOfWork: DriftUnitOfWork(db),
			ids: SequentialIdGenerator(),
		);
	});

	tearDown(() async {
		await db.close();
		await workDir.delete(recursive: true);
	});

	test('createDeck and addCard store a user deck with a new card', () async {
		// Arrange & Act
		final deck = await service.createDeck('  My words ');
		final card = await service.addCard(deck.id, sampleContent(headword: 'zeal'));

		// Assert
		expect(deck.name, 'My words');
		expect(deck.source, DeckSource.userCreated);
		expect((await cards.findById(card.id))!.content.headword, 'zeal');
		expect((await service.listDecks()).last.id, deck.id);
	});

	test('editCard replaces content and keeps the schedule', () async {
		// Arrange
		final dueAt = DateTime(2026, 12, 20);
		await cards.save(reviewTestCard(id: 'c', dueAt: dueAt));

		// Act
		await service.editCard(const CardId('c'), WordContent(headword: 'monster', meaningZh: '怪物'));

		// Assert
		final card = (await cards.findById(const CardId('c')))!;
		expect(card.content.meaningZh, '怪物');
		expect(card.dueAt, dueAt);
	});

	test('editCard and addCard refuse built-in decks (BR-11)', () async {
		// Arrange
		const builtInId = DeckId('builtin');
		await decks.save(Deck.createBuiltIn(id: builtInId, name: 'TOEIC', version: '1'));
		await cards.save(newTestCard(id: 'b', deckId: builtInId));

		// Act & Assert
		await expectLater(
			service.editCard(const CardId('b'), sampleContent()),
			throwsA(isA<DeckNotEditableException>()),
		);
		await expectLater(service.addCard(builtInId, sampleContent()), throwsA(isA<DeckNotEditableException>()));
	});

	test('editCard and deleteDeck report unknown ids', () async {
		// Arrange & Act & Assert
		await expectLater(service.editCard(const CardId('nope'), sampleContent()), throwsA(isA<CardNotFoundException>()));
		await expectLater(service.deleteDeck(const DeckId('nope')), throwsA(isA<DeckNotFoundException>()));
	});

	test('deleteDeck removes the deck, its cards, review logs and audio (Q-F)', () async {
		// Arrange
		await cards.save(newTestCard(id: 'c'));
		await DriftReviewLogRepository(db).append(testLog('c', Rating.good, DateTime(2026, 12, 1)));
		final audioSource = File('${workDir.path}/src.mp3')..writeAsBytesSync([1, 2, 3]);
		final audio = await media.saveAudio(
			deckId: testDeckId,
			cardId: const CardId('c'),
			sourcePath: audioSource.path,
			originalFileName: 'x.mp3',
		);

		// Act
		await service.deleteDeck(testDeckId);

		// Assert
		expect(await decks.findById(testDeckId), isNull);
		expect(await cards.findById(const CardId('c')), isNull);
		expect(await DriftReviewLogRepository(db).findRecentHistories(null, 10), isEmpty);
		expect(File(media.resolvePath(audio)).existsSync(), isFalse);
	});

	test('createDeck rejects a blank name', () {
		// Arrange & Act & Assert
		expect(service.createDeck('   '), throwsA(isA<InvalidDeckNameException>()));
	});
}
