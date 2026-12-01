import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/fake_scheduling_algorithm.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);
	final memory = MemoryState(stability: 1, difficulty: 5, lastReviewedAt: now);

	Card restoreWith(CardState state, int? learningStep) => Card.restore(
		id: const CardId('c'),
		deckId: testDeckId,
		content: sampleContent(),
		state: state,
		memory: memory,
		dueAt: now,
		learningStep: learningStep,
		scheduledDays: 0,
		reps: 1,
		lapses: 0,
	);

	group('Card learningStep', () {
		test('copies the learning step from the scheduling result and passes it back in', () {
			// Arrange
			final card = newTestCard();
			final algorithm = FakeSchedulingAlgorithm(resultState: CardState.learning, intervalDays: 0);
			final scheduler = Scheduler(algorithm, 0.9);

			// Act
			card.applyReview(rating: Rating.good, source: ReviewSource.study, now: now, scheduler: scheduler);
			card.applyReview(
				rating: Rating.good,
				source: ReviewSource.study,
				now: now.add(const Duration(minutes: 10)),
				scheduler: scheduler,
			);

			// Assert
			expect(card.learningStep, 0);
			expect(algorithm.lastLearningStep, 0);
		});

		test('clears the learning step when the card graduates to review', () {
			// Arrange
			final card = reviewTestCard(dueAt: now, scheduledDays: 0, state: CardState.learning);
			final scheduler = Scheduler(FakeSchedulingAlgorithm(intervalDays: 3), 0.9);

			// Act
			card.applyReview(rating: Rating.good, source: ReviewSource.study, now: now, scheduler: scheduler);

			// Assert
			expect(card.state, CardState.review);
			expect(card.learningStep, isNull);
		});

		test('restore rejects a learning card without a step', () {
			// Arrange & Act & Assert
			expect(() => restoreWith(CardState.learning, null), throwsArgumentError);
		});

		test('restore rejects a review card with a step', () {
			// Arrange & Act & Assert
			expect(() => restoreWith(CardState.review, 0), throwsArgumentError);
		});

		test('restore rejects a negative step', () {
			// Arrange & Act & Assert
			expect(() => restoreWith(CardState.relearning, -1), throwsArgumentError);
		});
	});

	group('SchedulingResult learningStep', () {
		test('rejects a relearning result without a step', () {
			// Arrange
			SchedulingResult create() => SchedulingResult(
				memory: memory,
				state: CardState.relearning,
				dueAt: now.add(const Duration(minutes: 10)),
				scheduledDays: 0,
			);

			// Act & Assert
			expect(create, throwsArgumentError);
		});
	});
}
