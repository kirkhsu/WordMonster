import '../shared/ids.dart';
import 'review_log.dart';
import 'weak_word_list.dart';

/// Append-only persistence port for ReviewLog (BR-02). There is deliberately
/// no update or delete; deck deletion cascades through DeckRepository.
abstract interface class ReviewLogRepository {
	/// Throws if a log with the same id already exists.
	Future<void> append(ReviewLog log);

	/// Appends many logs in one batch (backup restore).
	Future<void> appendAll(List<ReviewLog> logs);

	/// For every card with logs (optionally limited to [deckId]), its most
	/// recent [windowSize] logs, newest first.
	Future<List<CardLogHistory>> findRecentHistories(DeckId? deckId, int windowSize);
}
