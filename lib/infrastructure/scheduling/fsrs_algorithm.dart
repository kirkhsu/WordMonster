import 'package:fsrs/fsrs.dart' as fsrs;

import '../../domain/domain.dart';

/// Adapter from the domain [SchedulingAlgorithm] port to `package:fsrs`.
///
/// The fsrs model never leaks into the domain: cards are mapped to a
/// throw-away `fsrs.Card` per call. fsrs requires UTC; results are returned
/// in local time like the rest of the domain.
///
/// Mapping of states: domain newCard == fsrs learning at step 0 without
/// stability/difficulty; other states map one to one.
final class FsrsAlgorithm implements SchedulingAlgorithm {
	/// [enableFuzzing] spreads Review intervals randomly (production default);
	/// disable it in tests for deterministic results.
	FsrsAlgorithm({bool enableFuzzing = true}) : _enableFuzzing = enableFuzzing;

	final bool _enableFuzzing;

	/// fsrs.Scheduler is immutable per retention; cache one per value.
	final Map<double, fsrs.Scheduler> _schedulers = <double, fsrs.Scheduler>{};

	fsrs.Scheduler _schedulerFor(double desiredRetention) => _schedulers.putIfAbsent(
		desiredRetention,
		() => fsrs.Scheduler(desiredRetention: desiredRetention, enableFuzzing: _enableFuzzing),
	);

	@override
	SchedulingResult next({
		required MemoryState? memory,
		required CardState state,
		required int? learningStep,
		required Rating rating,
		required DateTime now,
		required double desiredRetention,
	}) {
		final nowUtc = now.toUtc();
		final input = fsrs.Card(
			cardId: 0,
			state: _toFsrsState(state),
			step: state == CardState.newCard ? 0 : learningStep,
			stability: memory?.stability,
			difficulty: memory?.difficulty,
			due: nowUtc,
			lastReview: memory?.lastReviewedAt.toUtc(),
		);

		final output = _schedulerFor(desiredRetention)
			.reviewCard(input, fsrs.Rating.fromValue(rating.value), reviewDateTime: nowUtc)
			.card;

		final nextState = _fromFsrsState(output.state);
		return SchedulingResult(
			memory: MemoryState(
				stability: output.stability!,
				difficulty: output.difficulty!,
				lastReviewedAt: now,
			),
			state: nextState,
			dueAt: output.due.toLocal(),
			scheduledDays: nextState == CardState.review ? output.due.difference(nowUtc).inDays : 0,
			learningStep: nextState.usesLearningSteps ? output.step : null,
		);
	}

	@override
	double retrievability(MemoryState memory, DateTime now) {
		final card = fsrs.Card(
			cardId: 0,
			state: fsrs.State.review,
			stability: memory.stability,
			difficulty: memory.difficulty,
			lastReview: memory.lastReviewedAt.toUtc(),
		);
		// Retention does not affect the forgetting curve; any cached scheduler works.
		return _schedulerFor(Scheduler.maxDesiredRetention)
			.getCardRetrievability(card, currentDateTime: now.toUtc());
	}

	static fsrs.State _toFsrsState(CardState state) => switch (state) {
		CardState.newCard || CardState.learning => fsrs.State.learning,
		CardState.review => fsrs.State.review,
		CardState.relearning => fsrs.State.relearning,
	};

	static CardState _fromFsrsState(fsrs.State state) => switch (state) {
		fsrs.State.learning => CardState.learning,
		fsrs.State.review => CardState.review,
		fsrs.State.relearning => CardState.relearning,
	};
}
