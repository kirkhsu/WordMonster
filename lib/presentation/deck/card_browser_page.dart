import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:material_ui/material_ui.dart' as material show Card;

import '../../app/di/service_locator.dart';
import '../../application/deck/deck_service.dart';
import '../../domain/domain.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';
import '../common/pronounce_button.dart';
import '../theme/app_theme.dart';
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

class _CardBrowserView extends StatefulWidget {
	const _CardBrowserView({required this.deck});

	final Deck deck;

	@override
	State<_CardBrowserView> createState() => _CardBrowserViewState();
}

class _CardBrowserViewState extends State<_CardBrowserView> {
	final _searchController = TextEditingController();

	@override
	void dispose() {
		_searchController.dispose();
		super.dispose();
	}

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
				icon: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.error, size: 28),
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
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		final cubit = context.read<CardBrowserCubit>();
		final editable = widget.deck.isContentEditable;

		return Scaffold(
			appBar: AppBar(title: Text(widget.deck.name)),
			body: Column(
				children: [
					Padding(
						padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
						child: TextField(
							key: const Key('cards.search'),
							controller: _searchController,
							decoration: InputDecoration(
								prefixIcon: const Icon(Icons.search_rounded),
								hintText: l10n.cardsSearch,
								suffixIcon: _searchController.text.isEmpty
									? null
									: IconButton(
										icon: const Icon(Icons.close_rounded, size: 20),
										onPressed: () {
											_searchController.clear();
											cubit.search('');
											setState(() {});
										},
									),
							),
							onChanged: (value) {
								setState(() {});
								cubit.search(value);
							},
						),
					),
					if (!editable)
						Padding(
							padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
							child: Container(
								width: double.infinity,
								padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
								decoration: BoxDecoration(
									color: colors.infoContainer.withValues(alpha: 0.7),
									borderRadius: BorderRadius.circular(12),
								),
								child: Row(
									children: [
										Icon(Icons.info_outline_rounded, size: 16, color: colors.onInfoContainer),
										const SizedBox(width: 8),
										Expanded(
											child: Text(
												l10n.cardsReadOnly,
												style: theme.textTheme.bodySmall?.copyWith(color: colors.onInfoContainer),
											),
										),
									],
								),
							),
						),
					Expanded(
						child: BlocBuilder<CardBrowserCubit, CardBrowserState>(
							builder: (context, state) {
								if (state.error != null && state.cards.isEmpty) {
									return FailureView(message: ErrorMessages.of(l10n, state.error!), onRetry: () => cubit.search(state.query));
								}
								if (!state.loading && state.cards.isEmpty) {
									return Center(
										child: Column(
											mainAxisSize: MainAxisSize.min,
											children: [
												Icon(Icons.search_off_rounded, size: 48, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
												const SizedBox(height: 12),
												Text(l10n.cardsEmpty, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
											],
										),
									);
								}
								return NotificationListener<ScrollNotification>(
									onNotification: (notification) {
										if (notification.metrics.extentAfter < 300) {
											cubit.loadMore();
										}
										return false;
									},
									child: ListView.separated(
										padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
										itemCount: state.cards.length + (state.loading ? 1 : 0),
										separatorBuilder: (_, __) => const SizedBox(height: 8),
										itemBuilder: (context, index) {
											if (index == state.cards.length) {
												return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
											}
											final card = state.cards[index];
											return material.Card(
												key: Key('card.${card.id.value}'),
												clipBehavior: Clip.antiAlias,
												child: InkWell(
													onTap: editable ? () => _edit(context, card) : null,
													child: Padding(
														padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
														child: Row(
															children: [
																Expanded(
																	child: Column(
																		crossAxisAlignment: CrossAxisAlignment.start,
																		children: [
																			Row(
																				children: [
																					Flexible(
																						child: Text(
																							card.content.headword,
																							style: theme.textTheme.titleMedium,
																							overflow: TextOverflow.ellipsis,
																						),
																					),
																					if (card.content.phonetic != null) ...[
																						const SizedBox(width: 8),
																						Flexible(
																							child: Text(
																								card.content.phonetic!,
																								style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
																								overflow: TextOverflow.ellipsis,
																							),
																						),
																					],
																				],
																			),
																			const SizedBox(height: 3),
																			Text(
																				card.content.meaningZh.split('\n').first,
																				maxLines: 1,
																				overflow: TextOverflow.ellipsis,
																				style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
																			),
																		],
																	),
																),
																const SizedBox(width: 4),
																PronounceButton(content: card.content),
																if (editable)
																	IconButton(
																		key: Key('card.delete.${card.id.value}'),
																		tooltip: l10n.cardDelete,
																		icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.onSurfaceVariant),
																		onPressed: () => _delete(context, card),
																	),
															],
														),
													),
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
