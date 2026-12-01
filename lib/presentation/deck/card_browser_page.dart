import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;

import '../../app/di/service_locator.dart';
import '../../application/deck/deck_service.dart';
import '../../domain/domain.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';
import '../common/pronounce_button.dart';
import 'deck_dialogs.dart';

final class CardBrowserState {
	const CardBrowserState({
		required this.cards,
		required this.query,
		required this.hasMore,
		required this.loading,
		this.error,
	});

	static const CardBrowserState initial = CardBrowserState(cards: [], query: '', hasMore: true, loading: true);

	final List<Card> cards;
	final String query;
	final bool hasMore;
	final bool loading;
	final Object? error;

	CardBrowserState copyWith({List<Card>? cards, String? query, bool? hasMore, bool? loading, Object? error}) =>
		CardBrowserState(
			cards: cards ?? this.cards,
			query: query ?? this.query,
			hasMore: hasMore ?? this.hasMore,
			loading: loading ?? this.loading,
			error: error,
		);
}

/// Paged, searchable card list of one deck (FR-01).
class CardBrowserCubit extends Cubit<CardBrowserState> {
	CardBrowserCubit({required DeckService decks, required this.deckId})
		: _decks = decks,
			super(CardBrowserState.initial);

	static const int pageSize = 50;

	final DeckService _decks;
	final DeckId deckId;
	int _generation = 0;

	/// Starts a new search (empty query lists all cards).
	Future<void> search(String query) async {
		final generation = ++_generation;
		emit(CardBrowserState(cards: const [], query: query, hasMore: true, loading: true));
		await _loadPage(generation);
	}

	Future<void> loadMore() async {
		if (state.loading || !state.hasMore) {
			return;
		}
		emit(state.copyWith(loading: true));
		await _loadPage(_generation);
	}

	Future<void> _loadPage(int generation) async {
		try {
			final page = await _decks.listCards(deckId, query: state.query, offset: state.cards.length, limit: pageSize);
			// A newer search started meanwhile: drop this stale page.
			if (generation != _generation) {
				return;
			}
			emit(state.copyWith(cards: [...state.cards, ...page], hasMore: page.length == pageSize, loading: false));
		} catch (error, stackTrace) {
			reportError('CardBrowserCubit.loadPage', error, stackTrace);
			emit(state.copyWith(loading: false, error: error));
		}
	}

	Future<void> edit(Card card, WordContent content) async {
		await _decks.editCard(card.id, content);
		await search(state.query);
	}

	Future<void> delete(Card card) async {
		await _decks.deleteCard(card.id);
		emit(state.copyWith(cards: [for (final c in state.cards) if (c.id != card.id) c]));
	}
}

class CardBrowserPage extends StatelessWidget {
	const CardBrowserPage({super.key, required this.deck});

	final Deck deck;

	@override
	Widget build(BuildContext context) {
		return BlocProvider(
			create: (_) => CardBrowserCubit(decks: locator(), deckId: deck.id)..search(''),
			child: _CardBrowserView(deck: deck),
		);
	}
}

class _CardBrowserView extends StatelessWidget {
	const _CardBrowserView({required this.deck});

	final Deck deck;

	Future<void> _run(BuildContext context, Future<void> Function() command) async {
		final messenger = ScaffoldMessenger.of(context);
		final l10n = AppLocalizations.of(context);
		try {
			await command();
		} catch (error, stackTrace) {
			reportError('CardBrowserPage', error, stackTrace);
			messenger.showSnackBar(SnackBar(content: Text(ErrorMessages.of(l10n, error))));
		}
	}

	Future<void> _edit(BuildContext context, Card card) async {
		final cubit = context.read<CardBrowserCubit>();
		final content = await showAddCardDialog(context, initial: card.content);
		if (content != null && context.mounted) {
			await _run(context, () => cubit.edit(card, content));
		}
	}

	Future<void> _delete(BuildContext context, Card card) async {
		final cubit = context.read<CardBrowserCubit>();
		final l10n = AppLocalizations.of(context);
		final confirmed = await showDialog<bool>(
			context: context,
			builder: (context) => AlertDialog(
				title: Text(l10n.cardDeleteConfirmTitle(card.content.headword)),
				content: Text(l10n.cardDeleteConfirmBody),
				actions: [
					TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.actionCancel)),
					FilledButton(
						key: const Key('card.confirmDelete'),
						style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
						onPressed: () => Navigator.of(context).pop(true),
						child: Text(l10n.actionDelete),
					),
				],
			),
		);
		if ((confirmed ?? false) && context.mounted) {
			await _run(context, () => cubit.delete(card));
		}
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final cubit = context.read<CardBrowserCubit>();
		final editable = deck.isContentEditable;
		return Scaffold(
			appBar: AppBar(title: Text(deck.name)),
			body: Column(
				children: [
					Padding(
						padding: const EdgeInsets.all(12),
						child: TextField(
							key: const Key('cards.search'),
							decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.cardsSearch),
							onChanged: cubit.search,
						),
					),
					if (!editable)
						Padding(
							padding: const EdgeInsets.symmetric(horizontal: 16),
							child: Text(l10n.cardsReadOnly, style: Theme.of(context).textTheme.bodySmall),
						),
					Expanded(
						child: BlocBuilder<CardBrowserCubit, CardBrowserState>(
							builder: (context, state) {
								if (state.error != null && state.cards.isEmpty) {
									return FailureView(message: ErrorMessages.of(l10n, state.error!), onRetry: () => cubit.search(state.query));
								}
								if (!state.loading && state.cards.isEmpty) {
									return Center(child: Text(l10n.cardsEmpty));
								}
								return NotificationListener<ScrollNotification>(
									onNotification: (notification) {
										if (notification.metrics.extentAfter < 300) {
											cubit.loadMore();
										}
										return false;
									},
									child: ListView.builder(
										itemCount: state.cards.length + (state.loading ? 1 : 0),
										itemBuilder: (context, index) {
											if (index == state.cards.length) {
												return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
											}
											final card = state.cards[index];
											return ListTile(
												key: Key('card.${card.id.value}'),
												title: Text(card.content.headword),
												subtitle: Text(card.content.meaningZh.split('\n').first, maxLines: 1, overflow: TextOverflow.ellipsis),
												onTap: editable ? () => _edit(context, card) : null,
												trailing: Row(
													mainAxisSize: MainAxisSize.min,
													children: [
														PronounceButton(content: card.content),
														if (editable)
															IconButton(
																key: Key('card.delete.${card.id.value}'),
																tooltip: l10n.cardDelete,
																icon: const Icon(Icons.delete_outline),
																onPressed: () => _delete(context, card),
															),
													],
												),
											);
										},
									),
								);
							},
						),
					),
				],
			),
		);
	}
}
