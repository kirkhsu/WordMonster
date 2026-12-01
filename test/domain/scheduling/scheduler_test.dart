import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/fake_scheduling_algorithm.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);

	ReviewContext dueContext({required bool isDueToday}) => ReviewContext(
		state: CardState.review,
		memory: MemoryState(stability: 10, difficulty: 5, lastReviewedAt: DateTime(2026, 11, 21)),
		isDueToday: isDueToday,
	);

	group('Scheduler.decide', () {
		test('reschedules a study review and passes the desired retention', () {
			// Arrange
			final algorithm = FakeSchedulingAlgorithm(intervalDays: 7);
			final scheduler = Scheduler(algorithm, 0.9);

			// Act
			final decision = scheduler.decide(
				dueContext(isDueToday: true),
				Rating.good,
				ReviewSource.study,
				now,
			);

			// Assert
			expect(decision.affectsSchedule, isTrue);
			expect(decision.result!.dueAt, now.add(const Duration(days: 7)));
			expect(algorithm.lastDesiredRetention, 0.9);
			expect(algorithm.lastRating, Rating.good);
		});

		test('leaves the schedule unchanged for a correct battle answer on a card not due', () {
			// Arrange
			final algorithm = FakeSchedulingAlgorithm();
			final scheduler = Scheduler(algorithm, 0.9);

			// Act
			final decision = scheduler.decide(
				dueContext(isDueToday: false),
				Rating.good,
				ReviewSource.battle,
				now,
			);

			// Assert
			expect(decision.affectsSchedule, isFalse);
			expect(decision.result, isNull);
			expect(algorithm.callCount, 0);
		});

		test('reschedules a wrong weak-practice answer on a card not due', () {
			// Arrange
			final algorithm = FakeSchedulingAlgorithm(resultState: CardState.relearning, intervalDays: 0);
			final scheduler = Scheduler(algorithm, 0.9);

			// Act
			final decision = scheduler.decide(
				dueContext(isDueToday: false),
				Rating.again,
				ReviewSource.weakPractice,
				now,
			);

			// Assert
			expect(decision.affectsSchedule, isTrue);
			expect(algorithm.lastRating, Rating.again);
		});

		test('throws StateError when the algorithm returns dueAt not after now', () {
			// Arrange
			final algorithm = FakeSchedulingAlgorithm(dueOffsetOverride: Duration.zero);
			final scheduler = Scheduler(algorithm, 0.9);

			// Act
			SchedulingDecision decide() =>
				scheduler.decide(dueContext(isDueToday: true), Rating.good, ReviewSource.study, now);

			// Assert
			expect(decide, throwsStateError);
		});
	});

	group('Scheduler construction', () {
		test('accepts the boundary retentions', () {
			// Arrange & Act
			final low = Scheduler(FakeSchedulingAlgorithm(), Scheduler.minDesiredRetention);
			final high = Scheduler(FakeSchedulingAlgorithm(), Scheduler.maxDesiredRetention);

			// Assert
			expect(low.desiredRetention, 0.70);
			expect(high.desiredRetention, 0.97);
		});

		test('rejects retention outside [0.70, 0.97] and NaN', () {
			// Arrange
			Scheduler tooLow() => Scheduler(FakeSchedulingAlgorithm(), 0.69);
			Scheduler tooHigh() => Scheduler(FakeSchedulingAlgorithm(), 0.98);
			Scheduler notANumber() => Scheduler(FakeSchedulingAlgorithm(), double.nan);

			// Act & Assert
			expect(tooLow, throwsArgumentError);
			expect(tooHigh, throwsArgumentError);
			expect(notANumber, throwsArgumentError);
		});
	});

	group('SchedulingResult', () {
		test('rejects returning a card to the newCard state', () {
			// Arrange
			SchedulingResult create() => SchedulingResult(
				memory: MemoryState(stability: 1, difficulty: 5, lastReviewedAt: now),
				state: CardState.newCard,
				dueAt: now.add(const Duration(days: 1)),
				scheduledDays: 1,
			);

			// Act & Assert
			expect(create, throwsArgumentError);
		});

		test('rejects a negative interval', () {
			// Arrange
			SchedulingResult create() => SchedulingResult(
				memory: MemoryState(stability: 1, difficulty: 5, lastReviewedAt: now),
				state: CardState.review,
				dueAt: now.add(const Duration(days: 1)),
				scheduledDays: -1,
			);

			// Act & Assert
			expect(create, throwsArgumentError);
		});
	});
}
