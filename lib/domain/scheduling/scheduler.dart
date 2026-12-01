import '../srs/rating.dart';
import '../srs/review_source.dart';
import 'review_context.dart';
import 'review_policy.dart';
import 'scheduling_algorithm.dart';

/// Domain service: the only component allowed to compute a new schedule
/// for a card (BR-01). Lightweight; create one per request with the
/// learner's current desired retention.
final class Scheduler {
	Scheduler(this._algorithm, double desiredRetention) : _desiredRetention = desiredRetention {
		// Written as a negated range check so NaN is rejected as well.
		if (!(desiredRetention >= minDesiredRetention && desiredRetention <= maxDesiredRetention)) {
			throw ArgumentError.value(
				desiredRetention,
				'desiredRetention',
				'must be within [$minDesiredRetention, $maxDesiredRetention]',
			);
		}
	}

	static const double minDesiredRetention = 0.70;
	static const double maxDesiredRetention = 0.97;

	final SchedulingAlgorithm _algorithm;
	final double _desiredRetention;

	double get desiredRetention => _desiredRetention;

	/// Applies the policy for [source] and, if allowed, asks the algorithm
	/// for the next schedule.
	///
	/// Throws [StateError] if the algorithm breaks its contract
	/// (dueAt not after [now]).
	SchedulingDecision decide(
		ReviewContext context,
		Rating rating,
		ReviewSource source,
		DateTime now,
	) {
		final policy = ReviewPolicy.forSource(source);
		if (!policy.shouldReschedule(context, rating)) {
			return const SchedulingDecision.unchanged();
		}

		final result = _algorithm.next(
			memory: context.memory,
			state: context.state,
			learningStep: context.learningStep,
			rating: rating,
			now: now,
			desiredRetention: _desiredRetention,
		);
		if (!result.dueAt.isAfter(now)) {
			throw StateError('SchedulingAlgorithm contract violated: dueAt must be after now');
		}
		return SchedulingDecision.rescheduled(result);
	}
}

/// Outcome of [Scheduler.decide].
final class SchedulingDecision {
	const SchedulingDecision.unchanged()
		: affectsSchedule = false,
			result = null;

	const SchedulingDecision.rescheduled(SchedulingResult this.result) : affectsSchedule = true;

	final bool affectsSchedule;

	/// Non-null exactly when [affectsSchedule] is true.
	final SchedulingResult? result;
}
