import '../shared/ids.dart';
import 'deck.dart';

abstract interface class DeckRepository {
	Future<Deck?> findById(DeckId id);

	/// All decks in creation order.
	Future<List<Deck>> findAll();

	/// Upsert. Must never delete-and-reinsert, which would cascade to cards.
	Future<void> save(Deck deck);

	/// Deletes the deck together with its cards and review logs in one
	/// statement (Q-F). Media files are removed separately by the caller.
	Future<void> deleteCascade(DeckId id);
}
