import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_review_log_repository.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/test_doubles.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);
	final today = StudyDay.of(now);
	const otherDeck = DeckId('deck-2');

	late AppDatabase db;
	late DriftCardRepository repository;

	setUp(() {
		db = newTestDatabase();
		repository = DriftCardRepository(db);
	});

	tearDown(() => db.close());

	group('save and findById', () {
		test('round-trips every field with microsecond precision', () async {
			// Arrange
			final dueAt = DateTime(2026, 12, 3, 9, 15, 30, 123, 456);
			final card = Card.restore(
				id: const CardId('c1'),
				deckId: testDeckId,
				content: WordContent(
					headword: 'monster',
					meaningZh: '怪獸',
					partOfSpeech: 'n.',
					phonetic: '/ˈmɒnstə/',
					exampleSentence: 'A monster appeared.',
					audioRef: const AudioRef('media/monster.mp3'),
				),
				state: CardState.relearning,
				memory: MemoryState(stability: 2.5, difficulty: 6.25, lastReviewedAt: now),
				dueAt: dueAt,
				learningStep: 0,
				scheduledDays: 0,
				reps: 7,
				lapses: 2,
			);

			// Act
			await repository.save(card);
			final loaded = await repository.findById(const CardId('c1'));

			// Assert
			expect(loaded, isNotNull);
			expect(loaded!.content, card.content);
			expect(loaded.state, CardState.relearning);
			expect(loaded.memory, card.memory);
			expect(loaded.dueAt, dueAt);
			expect(loaded.learningStep, 0);
			expect(loaded.reps, 7);
			expect(loaded.lapses, 2);
		});

		test('returns null for an unknown id', () async {
			// Arrange & Act
			final loaded = await repository.findById(const CardId('missing'));

			// Assert
			expect(loaded, isNull);
		});

		test('rejects a corrupted row with a partial memory state', () async {
			// Arrange
			await db.into(db.cards).insert(CardsCompanion.insert(
				id: 'bad',
				deckId: testDeckId.value,
				headword: 'x',
				headwordKey: 'x',
				meaningZh: 'y',
				state: CardState.review,
				stability: const Value(1.0),
				dueAt: Value(now),
				scheduledDays: 1,
				reps: 1,
				lapses: 0,
			));

			// Act & Assert
			expect(repository.findById(const CardId('bad')), throwsArgumentError);
		});
	});

	group('queries', () {
		test('findDue returns learned cards due before the bound, earliest first, per deck', () async {
			// Arrange
			await repository.saveAll([
				reviewTestCard(id: 'late', dueAt: DateTime(2026, 12, 1, 9)),
				reviewTestCard(id: 'early', dueAt: DateTime(2026, 11, 30, 9)),
				reviewTestCard(id: 'boundary', dueAt: today.endsAt),
				reviewTestCard(id: 'other-deck', deckId: otherDeck, dueAt: DateTime(2026, 11, 29)),
				newTestCard(id: 'new'),
			]);

			// Act
			final due = await repository.findDue(testDeckId, today.endsAt, 10);
			final allDecks = await repository.findDue(null, today.endsAt, 10);

			// Assert
			expect(due.map((c) => c.id.value), ['early', 'late']);
			expect(allDecks.map((c) => c.id.value), ['other-deck', 'early', 'late']);
			expect(await repository.countDue(testDeckId, today.endsAt), 2);
		});

		test('findNew keeps creation order even after an upsert, and honours the limit', () async {
			// Arrange
			await repository.save(newTestCard(id: 'b-first'));
			await repository.save(newTestCard(id: 'a-second'));
			await repository.save(newTestCard(id: 'b-first')); // upsert must not reorder

			// Act
			final fresh = await repository.findNew(testDeckId, 10);
			final limited = await repository.findNew(testDeckId, 1);

			// Assert
			expect(fresh.map((c) => c.id.value), ['b-first', 'a-second']);
			expect(limited, hasLength(1));
		});

		test('findLearned excludes new cards and lists due cards first', () async {
			// Arrange
			await repository.saveAll([
				reviewTestCard(id: 'future', dueAt: DateTime(2026, 12, 20)),
				reviewTestCard(id: 'due', dueAt: DateTime(2026, 11, 30)),
				newTestCard(id: 'new'),
			]);

			// Act
			final learned = await repository.findLearned(testDeckId, 10);

			// Assert
			expect(learned.map((c) => c.id.value), ['due', 'future']);
		});

		test('findHeadwordIndex keys cards by case-insensitive headword, per deck (BR-10)', () async {
			// Arrange
			await repository.saveAll([
				newTestCard(id: 'a', headword: 'Monster'),
				newTestCard(id: 'b', headword: 'monster', deckId: otherDeck),
			]);

			// Act
			final index = await repository.findHeadwordIndex(testDeckId);

			// Assert
			expect(index, {'monster': const CardId('a')});
			expect(index[WordContent.normalizeHeadwordKey('  MONSTER ')], const CardId('a'));
		});

		test('countNewIntroducedOn counts only scheduling reviews of new cards on that study day', () async {
			// Arrange
			await repository.saveAll([newTestCard(id: 'a'), newTestCard(id: 'b'), newTestCard(id: 'c')]);
			final logs = DriftReviewLogRepository(db);
			await logs.append(testLog('a', Rating.good, now, stateBefore: CardState.newCard));
			await logs.append(testLog('b', Rating.good, today.startsAt.subtract(const Duration(minutes: 1)),
				stateBefore: CardState.newCard));
			await logs.append(testLog('c', Rating.good, now, stateBefore: CardState.newCard, affectsSchedule: false));
			await logs.append(testLog('a', Rating.good, now.add(const Duration(minutes: 5))));

			// Act
			final count = await repository.countNewIntroducedOn(today);

			// Assert
			expect(count, 1);
		});
	});
}
