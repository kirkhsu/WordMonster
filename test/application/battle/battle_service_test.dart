import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/battle/battle_service.dart';
import 'package:word_monster/application/collection/collect_on_battle_finished_handler.dart';
import 'package:word_monster/application/collection/collection_service.dart';
import 'package:word_monster/application/ports/player_level_reader.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/battle/in_memory_battle_session_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_monster_collection_repository.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/monster_fixtures.dart';
import '../../helpers/test_doubles.dart';
import '../study/study_test_context.dart';

final class FakeSpeciesRepository implements MonsterSpeciesRepository {
	FakeSpeciesRepository(this.catalog);

	final List<MonsterSpecies> catalog;

	@override
	Future<List<MonsterSpecies>> findAll() async => catalog;

	@override
	Future<MonsterSpecies?> findById(SpeciesId id) async => catalog.where((s) => s.id == id).firstOrNull;
}

final class FixedLevelReader implements PlayerLevelReader {
	@override
	Future<PlayerLevel> currentLevel() async => PlayerLevel(1);
}

void main() {
	final now = DateTime(2026, 12, 1, 10);
	late StudyTestContext context;
	late InMemoryBattleSessionRepository sessions;
	late DriftMonsterCollectionRepository collection;
	late FakeSpeciesRepository species;
	late BattleService service;

	setUp(() async {
		context = StudyTestContext(now: now);
		sessions = InMemoryBattleSessionRepository();
		collection = DriftMonsterCollectionRepository(context.db);
		species = FakeSpeciesRepository([testSpecies(id: 'inkblot', baseHp: 5)]);
		context.eventBus.subscribe(CollectOnBattleFinishedHandler(species: species, collection: collection));
		service = BattleService(
			decks: DriftDeckRepository(context.db),
			cards: context.cards,
			species: species,
			sessions: sessions,
			playerLevel: FixedLevelReader(),
			factory: BattleSessionFactory(random: Random(3)),
			enemySelector: EnemySelector(random: Random(3)),
			recorder: context.recorder,
			unitOfWork: context.unitOfWork,
			eventBus: context.eventBus,
			ids: SequentialIdGenerator(),
			clock: context.clock,
		);
		await context.cards.saveAll(learnedWords());
	});

	tearDown(() => context.close());

	int wrongIndex(BattleQuestion q) => (q.correctIndex + 1) % BattleQuestion.optionCount;

	Future<List<ReviewLog>> allLogs() async =>
		(await context.logs.findRecentHistories(null, 100)).expand((h) => h.logs).toList();

	group('startBattle', () {
		test('creates a 10-question battle against a common monster', () async {
			// Arrange & Act
			final session = await service.startBattle(testDeckId);

			// Assert
			expect(session.questions, hasLength(10));
			expect(session.enemy.id, const SpeciesId('inkblot'));
			expect(await service.findSession(session.id), same(session));
		});

		test('rejects an unknown deck and a deck with fewer than four learned cards (BR-12)', () async {
			// Arrange
			const otherDeck = DeckId('deck-2');
			await context.cards.saveAll(learnedWords(deckId: otherDeck).take(3).map((c) => learnedWord('${c.content.headword}x', c.content.meaningZh, deckId: otherDeck)).toList());

			// Act & Assert
			await expectLater(service.startBattle(const DeckId('nope')), throwsA(isA<DeckNotFoundException>()));
			await expectLater(service.startBattle(otherDeck), throwsA(isA<InsufficientLearnedCardsException>()));
		});
	});

	group('answer', () {
		test('logs a correct answer on a card that is not due without rescheduling (BR-04)', () async {
			// Arrange
			final session = await service.startBattle(testDeckId);
			final question = session.currentQuestion;
			final dueBefore = (await context.cards.findById(question.cardId))!.dueAt;

			// Act
			final outcome = await service.answer(session.id, question.correctIndex);

			// Assert
			expect(outcome.isCorrect, isTrue);
			expect(outcome.enemyHp.current, 4);
			final log = (await allLogs()).single;
			expect(log.source, ReviewSource.battle);
			expect(log.rating, Rating.good);
			expect(log.affectsSchedule, isFalse);
			expect((await context.cards.findById(question.cardId))!.dueAt, dueBefore);
		});

		test('reschedules the card on a wrong answer', () async {
			// Arrange
			final session = await service.startBattle(testDeckId);
			final question = session.currentQuestion;

			// Act
			final outcome = await service.answer(session.id, wrongIndex(question));

			// Assert
			expect(outcome.isCorrect, isFalse);
			expect(outcome.learnerHp.current, 2);
			final log = (await allLogs()).single;
			expect(log.rating, Rating.again);
			expect(log.affectsSchedule, isTrue);
		});

		test('winning captures the monster and ends the battle (BR-08)', () async {
			// Arrange
			final session = await service.startBattle(testDeckId);

			// Act
			late AnswerOutcome outcome;
			for (var i = 0; i < 5; i++) {
				outcome = await service.answer(session.id, session.currentQuestion.correctIndex);
			}

			// Assert
			expect(outcome.status, BattleStatus.won);
			expect((await collection.load()).owns(const SpeciesId('inkblot')), isTrue);
			expect(await service.findSession(session.id), isNull);
			await expectLater(service.answer(session.id, 0), throwsA(isA<BattleNotInProgressException>()));
			final bestiary = await CollectionService(species: species, collection: collection).bestiary();
			expect(bestiary.single.owned, isNotNull);
		});

		test('losing captures nothing', () async {
			// Arrange
			final session = await service.startBattle(testDeckId);

			// Act
			late AnswerOutcome outcome;
			for (var i = 0; i < 3; i++) {
				outcome = await service.answer(session.id, wrongIndex(session.currentQuestion));
			}

			// Assert
			expect(outcome.status, BattleStatus.lost);
			expect((await collection.load()).ownedMonsters, isEmpty);
			expect(await allLogs(), hasLength(3));
		});

		test('rejects an invalid option index without writing anything', () async {
			// Arrange
			final session = await service.startBattle(testDeckId);

			// Act & Assert
			await expectLater(service.answer(session.id, 4), throwsRangeError);
			expect(await allLogs(), isEmpty);
			expect(await service.findSession(session.id), isNotNull);
		});

		test('discards the battle and rolls back the answer when a handler fails', () async {
			// Arrange
			context.eventBus.subscribe(RecordingHandler<CardReviewed>(failWith: StateError('handler failed')));
			final session = await service.startBattle(testDeckId);

			// Act
			final attempt = service.answer(session.id, session.currentQuestion.correctIndex);

			// Assert
			await expectLater(attempt, throwsStateError);
			expect(await allLogs(), isEmpty);
			expect(await service.findSession(session.id), isNull);
		});
	});
}
