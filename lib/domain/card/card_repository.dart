import '../shared/ids.dart';
import '../shared/study_day.dart';
import 'card.dart';
import 'word_content.dart';

/// Persistence port for the Card aggregate (OOD 4.4).
///
/// "before" bounds are exclusive (`dueAt < before`), matching
/// [Card.isDue], which uses the exclusive [StudyDay.endsAt].
abstract interface class CardRepository {
	Future<Card?> findById(CardId id);

	/// Learned (non-new) cards with `dueAt < before`, earliest due first.
	/// [deckId] null means all decks.
	Future<List<Card>> findDue(DeckId? deckId, DateTime before, int limit);

	/// New cards in creation order.
	Future<List<Card>> findNew(DeckId? deckId, int limit);

	/// Learned cards of a deck, earliest due first, so due cards come first (BR-12).
	Future<List<Card>> findLearned(DeckId deckId, int limit);

	/// Number of cards that left the New state during [day] (BR-03).
	Future<int> countNewIntroducedOn(StudyDay day);

	Future<int> countDue(DeckId? deckId, DateTime before);

	/// All cards of a deck keyed by [WordContent.headwordKey], loaded in one
	/// query so bulk imports avoid one lookup per note (NFR-02).
	Future<Map<String, CardId>> findHeadwordIndex(DeckId deckId);

	/// Cards of a deck in creation order for browsing (FR-01). [query] filters
	/// headwords case-insensitively by prefix; null or blank lists all.
	Future<List<Card>> findByDeck(DeckId deckId, {String? query, required int offset, required int limit});

	/// Deletes a card; its review logs follow through the foreign key.
	Future<void> delete(CardId id);

	/// Upsert. Call inside a UnitOfWork.
	Future<void> save(Card card);

	/// Batch upsert. Call inside a UnitOfWork.
	Future<void> saveAll(List<Card> cards);
}
