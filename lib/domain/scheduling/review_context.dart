import '../srs/card_state.dart';
import '../srs/memory_state.dart';

/// Snapshot of a card handed to the Scheduler, so the Scheduler never depends
/// on Card itself (avoids a Card <-> Scheduler dependency cycle).
///
/// Invariants: [memory] is null iff [state] is newCard; [learningStep] is
/// non-null (>= 0) iff [state] is learning or relearning.
final class ReviewContext {
	ReviewContext({
		required this.state,
		required this.memory,
		required this.isDueToday,
		this.learningStep,
	}) {
		if ((state == CardState.newCard) != (memory == null)) {
			throw ArgumentError('memory must be null if and only if state is newCard');
		}
		checkLearningStep(state, learningStep);
	}

	final CardState state;
	final MemoryState? memory;
	final bool isDueToday;

	/// Zero-based index into the learning / relearning steps.
	final int? learningStep;

	/// Shared invariant check for every type that carries a learning step.
	static void checkLearningStep(CardState state, int? learningStep) {
		if (state.usesLearningSteps != (learningStep != null)) {
			throw ArgumentError('learningStep must be set if and only if state is learning or relearning');
		}
		if (learningStep != null && learningStep < 0) {
			throw ArgumentError.value(learningStep, 'learningStep', 'must not be negative');
		}
	}
}
