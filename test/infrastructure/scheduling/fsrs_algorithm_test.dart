import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/scheduling/fsrs_algorithm.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);
	final algorithm = FsrsAlgorithm(enableFuzzing: false);

	SchedulingResult review({
		required CardState state,
		MemoryState? memory,
		int? learningStep,
		required Rating rating,
		double desiredRetention = 0.9,
	}) =>
		algorithm.next(
			memory: memory,
			state: state,
			learningStep: learningStep,
			rating: rating,
			now: now,
			desiredRetention: desiredRetention,
		);

	final matureMemory = MemoryState(
		stability: 10,
		difficulty: 5,
		lastReviewedAt: now.subtract(const Duration(days: 10)),
	);

	group('FsrsAlgorithm.next (fuzz disabled)', () {
		test('moves a new card answered Good to learning step 1, due in 10 minutes', () {
			// Arrange & Act
			final result = review(state: CardState.newCard, rating: Rating.good);

			// Assert
			expect(result.state, CardState.learning);
			expect(result.learningStep, 1);
			expect(result.dueAt, now.add(const Duration(minutes: 10)));
			expect(result.scheduledDays, 0);
			expect(result.memory.lastReviewedAt, now);
		});

		test('keeps a new card answered Again at step 0, due in 1 minute', () {
			// Arrange & Act
			final result = review(state: CardState.newCard, rating: Rating.again);

			// Assert
			expect(result.state, CardState.learning);
			expect(result.learningStep, 0);
			expect(result.dueAt, now.add(const Duration(minutes: 1)));
		});

		test('graduates a new card answered Easy directly to review', () {
			// Arrange & Act
			final result = review(state: CardState.newCard, rating: Rating.easy);

			// Assert
			expect(result.state, CardState.review);
			expect(result.learningStep, isNull);
			expect(result.scheduledDays, greaterThanOrEqualTo(1));
			expect(result.dueAt, now.add(Duration(days: result.scheduledDays)));
		});

		test('graduates a card at the last learning step answered Good', () {
			// Arrange
			final learningMemory = MemoryState(stability: 3, difficulty: 5, lastReviewedAt: now.subtract(const Duration(minutes: 10)));

			// Act
			final result = review(state: CardState.learning, memory: learningMemory, learningStep: 1, rating: Rating.good);

			// Assert
			expect(result.state, CardState.review);
			expect(result.learningStep, isNull);
		});

		test('sends a forgotten review card to relearning step 0, due in 10 minutes', () {
			// Arrange & Act
			final result = review(state: CardState.review, memory: matureMemory, rating: Rating.again);

			// Assert
			expect(result.state, CardState.relearning);
			expect(result.learningStep, 0);
			expect(result.dueAt, now.add(const Duration(minutes: 10)));
			expect(result.memory.stability, lessThan(matureMemory.stability));
		});

		test('schedules shorter intervals for a higher desired retention', () {
			// Arrange & Act
			final strict = review(state: CardState.review, memory: matureMemory, rating: Rating.good, desiredRetention: 0.97);
			final relaxed = review(state: CardState.review, memory: matureMemory, rating: Rating.good, desiredRetention: 0.70);

			// Assert
			expect(strict.scheduledDays, lessThan(relaxed.scheduledDays));
		});

		test('is deterministic and returns local times', () {
			// Arrange & Act
			final first = review(state: CardState.review, memory: matureMemory, rating: Rating.good);
			final second = review(state: CardState.review, memory: matureMemory, rating: Rating.good);

			// Assert
			expect(first.dueAt, second.dueAt);
			expect(first.memory, second.memory);
			expect(first.dueAt.isUtc, isFalse);
		});
	});

	group('FsrsAlgorithm with fuzzing', () {
		test('still honours the dueAt-after-now contract for review cards', () {
			// Arrange
			final fuzzy = FsrsAlgorithm();

			// Act
			final results = [
				for (var i = 0; i < 20; i++)
					fuzzy.next(
						memory: matureMemory,
						state: CardState.review,
						learningStep: null,
						rating: Rating.good,
						now: now,
						desiredRetention: 0.9,
					),
			];

			// Assert
			for (final result in results) {
				expect(result.dueAt.isAfter(now), isTrue);
				expect(result.scheduledDays, greaterThanOrEqualTo(2));
			}
		});
	});

	group('FsrsAlgorithm.retrievability', () {
		test('starts near 1 and decays over time within [0, 1]', () {
			// Arrange
			final memory = MemoryState(stability: 5, difficulty: 5, lastReviewedAt: now);

			// Act
			final fresh = algorithm.retrievability(memory, now);
			final later = algorithm.retrievability(memory, now.add(const Duration(days: 30)));

			// Assert
			expect(fresh, closeTo(1, 1e-9));
			expect(later, lessThan(fresh));
			expect(later, inInclusiveRange(0, 1));
		});
	});
}
