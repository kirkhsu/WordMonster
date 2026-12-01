import '../shared/ids.dart';
import '../shared/study_day.dart';

enum QueueType {
	daily,
	weak,
}

/// In-session list of cards to review on one study day (UI session state,
/// not persisted). Cards rescheduled to later the same study day (FSRS
/// learning steps) are appended again at the end.
final class ReviewQueue {
	ReviewQueue({
		required this.type,
		required this.day,
		required Iterable<CardId> cardIds,
	}) : _cardIds = cardIds.toSet().toList(); // de-duplicate, keep order

	final QueueType type;
	final StudyDay day;
	final List<CardId> _cardIds;
	int _cursor = 0;

	/// The card to show next, or null when the queue is completed.
	/// Does not advance; call [onReviewed] after the answer is recorded.
	CardId? nextCardId() => _cursor < _cardIds.length ? _cardIds[_cursor] : null;

	/// Advances past [id]. [newDueAt] is the card's due time after the review,
	/// or null when the schedule did not change.
	///
	/// Throws [StateError] if [id] is not the current card.
	void onReviewed(CardId id, DateTime? newDueAt) {
		if (nextCardId() != id) {
			throw StateError('Reviewed card does not match the current queue position');
		}
		_cursor++;
		if (newDueAt != null && newDueAt.isBefore(day.endsAt)) {
			_cardIds.add(id);
		}
	}

	int get remaining => _cardIds.length - _cursor;

	bool get isCompleted => remaining == 0;
}
