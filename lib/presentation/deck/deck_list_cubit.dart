import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/deck/deck_service.dart';
import '../../application/ports/stats_query.dart';
import '../../application/progress/progress_query_service.dart';
import '../../domain/domain.dart';
import '../common/error_reporter.dart';

/// A deck with its card statistics for the deck list.
final class DeckOverview {
	const DeckOverview({required this.deck, required this.mastery});

	final Deck deck;
	final MasteryDistribution mastery;
}

sealed class DeckListState {
	const DeckListState();
}

final class DeckListLoading extends DeckListState {
	const DeckListLoading();
}

final class DeckListLoaded extends DeckListState {
	const DeckListLoaded(this.decks);

	final List<DeckOverview> decks;
}

final class DeckListFailure extends DeckListState {
	const DeckListFailure(this.error);

	final Object error;
}

/// View model of the deck list (FR-01, FR-09 deck completion, Q-F).
/// Commands rethrow domain errors so the page can show them.
class DeckListCubit extends Cubit<DeckListState> {
	DeckListCubit({required DeckService decks, required ProgressQueryService progress})
		: _decks = decks,
			_progress = progress,
			super(const DeckListLoading());

	final DeckService _decks;
	final ProgressQueryService _progress;

	Future<void> load() async {
		try {
			final decks = await _decks.listDecks();
			emit(DeckListLoaded([
				for (final deck in decks)
					DeckOverview(deck: deck, mastery: await _progress.getMasteryDistribution(deckId: deck.id)),
			]));
		} catch (error, stackTrace) {
			reportError('DeckListCubit.load', error, stackTrace);
			emit(DeckListFailure(error));
		}
	}

	Future<void> createDeck(String name) async {
		await _decks.createDeck(name);
		await load();
	}

	Future<void> addCard(DeckId deckId, WordContent content) async {
		await _decks.addCard(deckId, content);
		await load();
	}

	Future<void> deleteDeck(DeckId deckId) async {
		await _decks.deleteDeck(deckId);
		await load();
	}
}
