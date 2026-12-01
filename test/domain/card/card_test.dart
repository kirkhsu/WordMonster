import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/fake_scheduling_algorithm.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);
	final today = StudyDay.of(now);
	final notDueAt = DateTime(2026, 12, 10, 10);
	final dueAt = DateTime(2026, 12, 1, 8);

	group('Card.createNew', () {
		test('starts in newCard state without schedule', () {
			// Arrange & Act
			final card = newTestCard();

			// Assert
			expect(card.state, CardState.newCard);
			expect(card.memory, isNull);
			expect(card.dueAt, isNull);
			expect(card.isLearned, isFalse);
			expect(card.isDue(today), isFalse);
			expect(card.masteryLevel, MasteryLevel.newCard);
		});
	});

	group('Card.applyReview', () {
		test('schedules a new card on a study review and raises CardReviewed', () {
			// Arrange
			final card = newTestCard();
			final scheduler = Scheduler(FakeSchedulingAlgorithm(intervalDays: 3), 0.9);

			// Act
			final log = card.applyReview(
				rating: Rating.good,
				source: ReviewSource.study,
				now: now,
				scheduler: scheduler,
			);

			// Assert
			expect(card.state, CardState.review);
			expect(card.dueAt, now.add(const Duration(days: 3)));
			expect(card.reps, 1);
			expect(log.affectsSchedule, isTrue);
			expect(log.stateBefore, CardState.newCard);
			expect(log.scheduledDays, 3);
			final events = card.pullDomainEvents();
			expect(events, hasLength(1));
			final event = events.single as CardReviewed;
			expect(event.wasNew, isTrue);
			expect(event.studyDay, today);
			expect(event.source, ReviewSource.study);
		});

		test('only logs a correct battle answer on a card that is not due (BR-04)', () {
			// Arrange
			final card = reviewTestCard(dueAt: notDueAt, scheduledDays: 10);
			final algorithm = FakeSchedulingAlgorithm();
			final scheduler = Scheduler(algorithm, 0.9);

			// Act
			final log = card.applyReview(
				rating: Rating.good,
				source: ReviewSource.battle,
				now: now,
				scheduler: scheduler,
			);

			// Assert
			expect(log.affectsSchedule, isFalse);
			expect(log.scheduledDays, 10);
			expect(card.dueAt, notDueAt);
			expect(card.reps, 3);
			expect(algorithm.callCount, 0);
			final event = card.pullDomainEvents().single as CardReviewed;
			expect(event.wasNew, isFalse);
		});

		test('reschedules a correct battle answer on a card due today', () {
			// Arrange
			final card = reviewTestCard(dueAt: dueAt);
			final scheduler = Scheduler(FakeSchedulingAlgorithm(intervalDays: 15), 0.9);

			// Act
			final log = card.applyReview(
				rating: Rating.good,
				source: ReviewSource.battle,
				now: now,
				scheduler: scheduler,
			);

			// Assert
			expect(log.affectsSchedule, isTrue);
			expect(card.scheduledDays, 15);
			expect(card.reps, 4);
		});

		test('counts a lapse when a review card is forgotten in battle', () {
			// Arrange
			final card = reviewTestCard(dueAt: notDueAt);
			final scheduler = Scheduler(
				FakeSchedulingAlgorithm(resultState: CardState.relearning, intervalDays: 0),
				0.9,
			);

			// Act
			card.applyReview(
				rating: Rating.again,
				source: ReviewSource.battle,
				now: now,
				scheduler: scheduler,
			);

			// Assert
			expect(card.lapses, 1);
			expect(card.state, CardState.relearning);
		});

		test('does not count a lapse when a learning card is answered wrong', () {
			// Arrange
			final card = reviewTestCard(dueAt: dueAt, scheduledDays: 0, state: CardState.learning);
			final scheduler = Scheduler(
				FakeSchedulingAlgorithm(resultState: CardState.learning, intervalDays: 0),
				0.9,
			);

			// Act
			card.applyReview(
				rating: Rating.again,
				source: ReviewSource.study,
				now: now,
				scheduler: scheduler,
			);

			// Assert
			expect(card.lapses, 0);
		});

		test('generates distinct log ids for reviews at different instants', () {
			// Arrange
			final card = newTestCard();
			final scheduler = Scheduler(FakeSchedulingAlgorithm(), 0.9);

			// Act
			final first = card.applyReview(
				rating: Rating.again,
				source: ReviewSource.study,
				now: now,
				scheduler: scheduler,
			);
			final second = card.applyReview(
				rating: Rating.good,
				source: ReviewSource.study,
				now: now.add(const Duration(minutes: 1)),
				scheduler: scheduler,
			);

			// Assert
			expect(first.id, isNot(second.id));
		});
	});

	group('Card.pullDomainEvents', () {
		test('returns events once and then clears them', () {
			// Arrange
			final card = newTestCard();
			card.applyReview(
				rating: Rating.good,
				source: ReviewSource.study,
				now: now,
				scheduler: Scheduler(FakeSchedulingAlgorithm(), 0.9),
			);

			// Act
			final first = card.pullDomainEvents();
			final second = card.pullDomainEvents();

			// Assert
			expect(first, hasLength(1));
			expect(second, isEmpty);
		});
	});

	group('Card.isDue', () {
		test('is due when dueAt is before 04:00 of the next calendar day', () {
			// Arrange
			final card = reviewTestCard(dueAt: DateTime(2026, 12, 2, 3, 59));

			// Act & Assert
			expect(card.isDue(today), isTrue);
		});

		test('is not due when dueAt is exactly the end of the study day', () {
			// Arrange
			final card = reviewTestCard(dueAt: DateTime(2026, 12, 2, 4));

			// Act & Assert
			expect(card.isDue(today), isFalse);
		});
	});

	group('Card.masteryLevel', () {
		test('is young below 21 days and mature from 21 days', () {
			// Arrange
			final young = reviewTestCard(dueAt: notDueAt, scheduledDays: 20);
			final mature = reviewTestCard(dueAt: notDueAt, scheduledDays: 21);

			// Act & Assert
			expect(young.masteryLevel, MasteryLevel.young);
			expect(mature.masteryLevel, MasteryLevel.mature);
		});
	});

	group('Card.editContent', () {
		test('replaces content without touching the schedule', () {
			// Arrange
			final card = reviewTestCard(dueAt: notDueAt, scheduledDays: 10);
			final updated = WordContent(headword: 'monster', meaningZh: '怪物', partOfSpeech: 'n.');

			// Act
			card.editContent(updated);

			// Assert
			expect(card.content, updated);
			expect(card.id, const CardId('card-1'));
			expect(card.deckId, testDeckId);
			expect(card.dueAt, notDueAt);
			expect(card.scheduledDays, 10);
			expect(card.memory, isNotNull);
		});
	});

	group('Card.restore', () {
		test('rejects a newCard that carries a schedule', () {
			// Arrange
			Card restore() => Card.restore(
				id: const CardId('c'),
				deckId: testDeckId,
				content: sampleContent(),
				state: CardState.newCard,
				memory: MemoryState(stability: 1, difficulty: 5, lastReviewedAt: now),
				dueAt: now,
				learningStep: null,
				scheduledDays: 0,
				reps: 0,
				lapses: 0,
			);

			// Act & Assert
			expect(restore, throwsArgumentError);
		});

		test('rejects a review card without dueAt', () {
			// Arrange
			Card restore() => Card.restore(
				id: const CardId('c'),
				deckId: testDeckId,
				content: sampleContent(),
				state: CardState.review,
				memory: MemoryState(stability: 1, difficulty: 5, lastReviewedAt: now),
				dueAt: null,
				learningStep: null,
				scheduledDays: 1,
				reps: 1,
				lapses: 0,
			);

			// Act & Assert
			expect(restore, throwsArgumentError);
		});

		test('rejects negative counters', () {
			// Arrange
			Card restore() => Card.restore(
				id: const CardId('c'),
				deckId: testDeckId,
				content: sampleContent(),
				state: CardState.review,
				memory: MemoryState(stability: 1, difficulty: 5, lastReviewedAt: now),
				dueAt: notDueAt,
				learningStep: null,
				scheduledDays: 1,
				reps: -1,
				lapses: 0,
			);

			// Act & Assert
			expect(restore, throwsArgumentError);
		});
	});
}
