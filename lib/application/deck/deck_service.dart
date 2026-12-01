import '../../domain/domain.dart';
import '../ports/id_generator.dart';
import '../ports/media_store.dart';

/// Deck and card management (FR-01, BR-11, Q-F).
final class DeckService {
	DeckService({
		required DeckRepository decks,
		required CardRepository cards,
		required MediaStore media,
		required UnitOfWork unitOfWork,
		required IdGenerator ids,
	})  : _decks = decks,
			_cards = cards,
			_media = media,
			_unitOfWork = unitOfWork,
			_ids = ids;

	final DeckRepository _decks;
	final CardRepository _cards;
	final MediaStore _media;
	final UnitOfWork _unitOfWork;
	final IdGenerator _ids;

	/// Throws InvalidDeckNameException for an invalid name.
	Future<Deck> createDeck(String name) async {
		final deck = Deck.createUserDeck(id: DeckId(_ids.newId()), name: name);
		await _decks.save(deck);
		return deck;
	}

	Future<List<Deck>> listDecks() => _decks.findAll();

	/// Throws DeckNotFoundException or DeckNotEditableException.
	Future<Card> addCard(DeckId deckId, WordContent content) {
		return _unitOfWork.run(() async {
			await _editableDeck(deckId);
			final card = Card.createNew(id: CardId(_ids.newId()), deckId: deckId, content: content);
			await _cards.save(card);
			return card;
		});
	}

	/// Replaces the content only; the schedule is untouched.
	/// Throws CardNotFoundException, DeckNotEditableException.
	Future<void> editCard(CardId cardId, WordContent content) {
		return _unitOfWork.run(() async {
			final card = await _cards.findById(cardId);
			if (card == null) {
				throw CardNotFoundException('Card ${cardId.value} not found');
			}
			await _editableDeck(card.deckId);
			card.editContent(content);
			await _cards.save(card);
		});
	}

	/// Page of a deck's cards for the card browser (FR-01).
	Future<List<Card>> listCards(DeckId deckId, {String? query, int offset = 0, int limit = 50}) =>
		_cards.findByDeck(deckId, query: query, offset: offset, limit: limit);

	/// Deletes a card and its review logs, then its audio file.
	/// Throws CardNotFoundException, DeckNotEditableException (BR-11).
	Future<void> deleteCard(CardId cardId) async {
		final audio = await _unitOfWork.run(() async {
			final card = await _cards.findById(cardId);
			if (card == null) {
				throw CardNotFoundException('Card ${cardId.value} not found');
			}
			await _editableDeck(card.deckId);
			await _cards.delete(cardId);
			return card.content.audioRef;
		});
		if (audio != null) {
			await _media.deleteAudio([audio]);
		}
	}

	/// Deletes the deck, its cards and review logs in one transaction, then its
	/// audio files. The UI must have asked the learner to confirm (Q-F).
	Future<void> deleteDeck(DeckId deckId) async {
		await _unitOfWork.run(() async {
			final deck = await _decks.findById(deckId);
			if (deck == null) {
				throw DeckNotFoundException('Deck ${deckId.value} not found');
			}
			await _decks.deleteCascade(deckId);
		});
		// After commit: files cannot take part in the database transaction.
		await _media.deleteByDeck(deckId);
	}

	Future<Deck> _editableDeck(DeckId deckId) async {
		final deck = await _decks.findById(deckId);
		if (deck == null) {
			throw DeckNotFoundException('Deck ${deckId.value} not found');
		}
		if (!deck.isContentEditable) {
			throw DeckNotEditableException('Deck ${deckId.value} is read-only');
		}
		return deck;
	}
}
