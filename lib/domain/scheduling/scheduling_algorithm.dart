import '../srs/card_state.dart';
import '../srs/memory_state.dart';
import '../srs/rating.dart';
import 'review_context.dart';

/// Strategy that computes the next memory state (FSRS in production,
/// implemented by an infrastructure adapter).
///
/// Implementations must be deterministic for identical inputs, except for
/// optional interval fuzzing of Review-state intervals (enabled in production
/// to spread workload, disabled in tests).
abstract interface class SchedulingAlgorithm {
	/// Pre: [desiredRetention] within [0.70, 0.97];
	///      [memory] is null only when [state] is [CardState.newCard];
	///      [learningStep] is non-null only when [state] uses learning steps.
	/// Post: result.dueAt is strictly after [now].
	SchedulingResult next({
		required MemoryState? memory,
		required CardState state,
		required int? learningStep,
		required Rating rating,
		required DateTime now,
		required double desiredRetention,
	});

	/// Probability of recall at [now], within [0, 1].
	double retrievability(MemoryState memory, DateTime now);
}

/// Output of [SchedulingAlgorithm.next].
final class SchedulingResult {
	SchedulingResult({
		required this.memory,
		required this.state,
		required this.dueAt,
		required this.scheduledDays,
		this.learningStep,
	}) {
		if (state == CardState.newCard) {
			throw ArgumentError.value(state, 'state', 'a scheduled card cannot return to newCard');
		}
		if (scheduledDays < 0) {
			throw ArgumentError.value(scheduledDays, 'scheduledDays', 'must not be negative');
		}
		ReviewContext.checkLearningStep(state, learningStep);
	}

	final MemoryState memory;
	final CardState state;
	final DateTime dueAt;

	/// Interval in whole days (0 for intra-day learning steps).
	final int scheduledDays;

	/// Zero-based learning / relearning step; null in Review state.
	final int? learningStep;
}
