import '../review/card_reviewed.dart';
import '../review/review_log.dart';
import '../scheduling/review_context.dart';
import '../scheduling/scheduler.dart';
import '../shared/aggregate_root.dart';
import '../shared/ids.dart';
import '../shared/study_day.dart';
import '../srs/card_state.dart';
import '../srs/memory_state.dart';
import '../srs/rating.dart';
import '../srs/review_source.dart';
import 'mastery_level.dart';
import 'word_content.dart';

/// Aggregate root: a vocabulary item plus its spaced-repetition state.
///
/// Invariants:
/// - [memory] and [dueAt] are null if and only if [state] is newCard.
/// - [learningStep] is set if and only if [state] is learning or relearning.
/// - Schedule fields change only through [applyReview] (BR-01).
/// - Counters are never negative.
final class Card extends AggregateRoot {
	Card._({
		required CardId id,
		required DeckId deckId,
		required WordContent content,
		required CardState state,
		required MemoryState? memory,
		required DateTime? dueAt,
		required int? learningStep,
		required int scheduledDays,
		required int reps,
		required int lapses,
	})  : _id = id,
			_deckId = deckId,
			_content = content,
			_state = state,
			_memory = memory,
			_dueAt = dueAt,
			_learningStep = learningStep,
			_scheduledDays = scheduledDays,
			_reps = reps,
			_lapses = lapses;

	/// Creates a never-studied card.
	factory Card.createNew({
		required CardId id,
		required DeckId deckId,
		required WordContent content,
	}) {
		return Card._(
			id: id,
			deckId: deckId,
			content: content,
			state: CardState.newCard,
			memory: null,
			dueAt: null,
			learningStep: null,
			scheduledDays: 0,
			reps: 0,
			lapses: 0,
		);
	}

	/// Rehydrates a card from persistence. Invariants are re-validated because
	/// stored data may be corrupted; violations throw [ArgumentError].
	factory Card.restore({
		required CardId id,
		required DeckId deckId,
		required WordContent content,
		required CardState state,
		required MemoryState? memory,
		required DateTime? dueAt,
		required int? learningStep,
		required int scheduledDays,
		required int reps,
		required int lapses,
	}) {
		final isNew = state == CardState.newCard;
		if (isNew != (memory == null) || isNew != (dueAt == null)) {
			throw ArgumentError('memory and dueAt must be null if and only if state is newCard');
		}
		if (scheduledDays < 0 || reps < 0 || lapses < 0) {
			throw ArgumentError('scheduledDays, reps and lapses must not be negative');
		}
		ReviewContext.checkLearningStep(state, learningStep);
		return Card._(
			id: id,
			deckId: deckId,
			content: content,
			state: state,
			memory: memory,
			dueAt: dueAt,
			learningStep: learningStep,
			scheduledDays: scheduledDays,
			reps: reps,
			lapses: lapses,
		);
	}

	final CardId _id;
	final DeckId _deckId;
	WordContent _content;
	CardState _state;
	MemoryState? _memory;
	DateTime? _dueAt;
	int? _learningStep;
	int _scheduledDays;
	int _reps;
	int _lapses;

	CardId get id => _id;
	DeckId get deckId => _deckId;
	WordContent get content => _content;
	CardState get state => _state;
	MemoryState? get memory => _memory;
	DateTime? get dueAt => _dueAt;

	/// Zero-based learning / relearning step; null for New and Review cards.
	int? get learningStep => _learningStep;
	int get scheduledDays => _scheduledDays;

	/// Number of reviews that changed the schedule.
	int get reps => _reps;

	/// Number of times the card was forgotten while in Review state.
	int get lapses => _lapses;

	bool get isLearned => _state != CardState.newCard;

	MasteryLevel get masteryLevel => MasteryLevel.from(_state, _scheduledDays);

	/// Due when the due time falls before the end of [day]. New cards are never
	/// "due"; they enter the daily queue through the new-card limit (BR-03).
	bool isDue(StudyDay day) {
		final dueAt = _dueAt;
		return dueAt != null && dueAt.isBefore(day.endsAt);
	}

	/// Replaces the vocabulary content. Deck editability (BR-11) is checked by
	/// the application layer, which knows the owning deck.
	void editContent(WordContent content) {
		_content = content;
	}

	/// Records an answer. The schedule changes only if the policy for [source]
	/// allows it (BR-04). Always returns a log and raises [CardReviewed] (BR-02).
	ReviewLog applyReview({
		required Rating rating,
		required ReviewSource source,
		required DateTime now,
		required Scheduler scheduler,
	}) {
		final today = StudyDay.of(now);
		final stateBefore = _state;
		final decision = scheduler.decide(_toReviewContext(today), rating, source, now);

		final result = decision.result;
		if (result != null) {
			if (rating == Rating.again && stateBefore == CardState.review) {
				_lapses++;
			}
			_state = result.state;
			_memory = result.memory;
			_dueAt = result.dueAt;
			_learningStep = result.learningStep;
			_scheduledDays = result.scheduledDays;
			_reps++;
		}

		addEvent(CardReviewed(
			cardId: _id,
			rating: rating,
			source: source,
			wasNew: stateBefore == CardState.newCard && decision.affectsSchedule,
			studyDay: today,
			occurredAt: now,
		));

		return ReviewLog(
			id: LogId.of(_id, now),
			cardId: _id,
			rating: rating,
			source: source,
			reviewedAt: now,
			stateBefore: stateBefore,
			scheduledDays: _scheduledDays,
			affectsSchedule: decision.affectsSchedule,
		);
	}

	ReviewContext _toReviewContext(StudyDay today) => ReviewContext(
		state: _state,
		memory: _memory,
		isDueToday: isDue(today),
		learningStep: _learningStep,
	);
}
