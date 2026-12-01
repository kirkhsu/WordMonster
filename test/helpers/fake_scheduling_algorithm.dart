import 'package:word_monster/domain/domain.dart';

/// Deterministic test double for [SchedulingAlgorithm] that records calls.
final class FakeSchedulingAlgorithm implements SchedulingAlgorithm {
	FakeSchedulingAlgorithm({
		this.intervalDays = 3,
		this.resultState = CardState.review,
		this.dueOffsetOverride,
	});

	final int intervalDays;
	final CardState resultState;

	/// When set, dueAt = now + this offset (used to break the contract).
	final Duration? dueOffsetOverride;

	int callCount = 0;
	Rating? lastRating;
	CardState? lastState;
	int? lastLearningStep;
	double? lastDesiredRetention;

	@override
	SchedulingResult next({
		required MemoryState? memory,
		required CardState state,
		required int? learningStep,
		required Rating rating,
		required DateTime now,
		required double desiredRetention,
	}) {
		callCount++;
		lastRating = rating;
		lastState = state;
		lastLearningStep = learningStep;
		lastDesiredRetention = desiredRetention;
		return SchedulingResult(
			memory: MemoryState(
				stability: intervalDays <= 0 ? 0.1 : intervalDays.toDouble(),
				difficulty: 5,
				lastReviewedAt: now,
			),
			state: resultState,
			dueAt: now.add(dueOffsetOverride ?? _defaultOffset()),
			scheduledDays: intervalDays,
			learningStep: resultState.usesLearningSteps ? 0 : null,
		);
	}

	/// A zero-day interval models an intra-day FSRS learning step (10 minutes),
	/// so dueAt stays strictly after now as the contract requires.
	Duration _defaultOffset() =>
		intervalDays > 0 ? Duration(days: intervalDays) : const Duration(minutes: 10);

	@override
	double retrievability(MemoryState memory, DateTime now) => 0.9;
}
