import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart' show DeckSource, QueueType;
import '../../l10n/generated/app_localizations.dart';
import '../common/adaptive_layout.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';
import '../import/import_page.dart';
import '../study/study_page.dart';
import '../theme/app_theme.dart';
import 'card_browser_page.dart';
import 'deck_dialogs.dart';
import 'deck_list_cubit.dart';

class DecksPage extends StatelessWidget {
	const DecksPage({super.key});

	@override
	Widget build(BuildContext context) {
		return BlocProvider(
			create: (_) => DeckListCubit(decks: locator(), progress: locator())..load(),
			child: const _DecksView(),
		);
	}
}

enum _DeckAction { study, browse, addCard, delete }

class _DecksView extends StatelessWidget {
	const _DecksView();

	/// Runs a command and shows its error, if any, in a snack bar.
	Future<void> _run(BuildContext context, Future<void> Function() command) async {
		final messenger = ScaffoldMessenger.of(context);
		final l10n = AppLocalizations.of(context);
		try {
			await command();
		} catch (error, stackTrace) {
			reportError('_DecksView._run', error, stackTrace);
			messenger.showSnackBar(SnackBar(content: Text(ErrorMessages.of(l10n, error))));
		}
	}

	Future<void> _createDeck(BuildContext context) async {
		final cubit = context.read<DeckListCubit>();
		final name = await showCreateDeckDialog(context);
		if (name != null && context.mounted) {
			await _run(context, () => cubit.createDeck(name));
		}
	}

	Future<void> _import(BuildContext context) async {
		final cubit = context.read<DeckListCubit>();
		await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ImportPage()));
		await cubit.load();
	}

	Future<void> _onAction(BuildContext context, DeckOverview overview, _DeckAction action) async {
		final cubit = context.read<DeckListCubit>();
		final deck = overview.deck;
		switch (action) {
			case _DeckAction.study:
				await Navigator.of(context).push(MaterialPageRoute<void>(
					builder: (_) => StudyPage(queueType: QueueType.daily, deckId: deck.id),
				));
				await cubit.load();
			case _DeckAction.browse:
				await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CardBrowserPage(deck: deck)));
				await cubit.load();
			case _DeckAction.addCard:
				final content = await showAddCardDialog(context);
				if (content != null && context.mounted) {
					await _run(context, () => cubit.addCard(deck.id, content));
				}
			case _DeckAction.delete:
				if (await confirmDeleteDeck(context, deck.name) && context.mounted) {
					await _run(context, () => cubit.deleteDeck(deck.id));
				}
		}
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		return Scaffold(
			appBar: AppBar(
				title: Text(l10n.decksTitle),
				actions: [
					Padding(
						padding: const EdgeInsets.only(right: 8),
						child: IconButton.filledTonal(
							key: const Key('decks.create'),
							tooltip: l10n.deckCreate,
							style: IconButton.styleFrom(
								backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
							),
							icon: const Icon(Icons.create_new_folder_outlined),
							onPressed: () => _createDeck(context),
						),
					),
				],
			),
			floatingActionButton: FloatingActionButton.extended(
				key: const Key('decks.import'),
				icon: const Icon(Icons.file_download_outlined),
				label: Text(l10n.deckImport),
				onPressed: () => _import(context),
			),
			body: BlocBuilder<DeckListCubit, DeckListState>(
				builder: (context, state) => switch (state) {
					DeckListLoading() => const Center(child: CircularProgressIndicator()),
					DeckListFailure(:final error) => FailureView(
						message: ErrorMessages.of(l10n, error),
						onRetry: context.read<DeckListCubit>().load,
					),
					DeckListLoaded(:final decks) when decks.isEmpty => Center(
						child: Padding(
							padding: const EdgeInsets.all(32),
							child: Column(
								mainAxisSize: MainAxisSize.min,
								children: [
									Container(
										width: 76,
										height: 76,
										decoration: BoxDecoration(
											color: theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
											shape: BoxShape.circle,
										),
										child: Icon(Icons.style_rounded, size: 38, color: theme.colorScheme.primary),
									),
									const SizedBox(height: 16),
									Text(
										l10n.decksEmpty,
										textAlign: TextAlign.center,
										style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.5),
									),
								],
							),
						),
					),
					DeckListLoaded(:final decks) => AdaptiveContent(
						maxWidth: 1040,
						child: ListView.separated(
							padding: EdgeInsets.fromLTRB(AdaptiveLayout.horizontalPadding(context), 8, AdaptiveLayout.horizontalPadding(context), 96),
							itemCount: decks.length,
							separatorBuilder: (_, __) => const SizedBox(height: 12),
							itemBuilder: (context, index) => _DeckCard(
								overview: decks[index],
								onAction: (action) => _onAction(context, decks[index], action),
							),
						),
					),
				},
			),
		);
	}
}

class _DeckCard extends StatelessWidget {
	const _DeckCard({required this.overview, required this.onAction});

	final DeckOverview overview;
	final ValueChanged<_DeckAction> onAction;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final scheme = theme.colorScheme;
		final colors = AppColors.of(context);
		final deck = overview.deck;
		final mastery = overview.mastery;
		final percent = (mastery.completion * 100).round();

		final (String source, IconData sourceIcon, Color badgeBg, Color badgeFg) = switch (deck.source) {
			DeckSource.builtIn => (l10n.deckSourceBuiltIn, Icons.verified_outlined, colors.infoContainer, colors.onInfoContainer),
			DeckSource.ankiImport => (l10n.deckSourceImported, Icons.inventory_2_outlined, scheme.primaryContainer, scheme.onPrimaryContainer),
			DeckSource.userCreated => (l10n.deckSourceUser, Icons.edit_note_rounded, colors.successContainer, colors.onSuccessContainer),
		};

		return FocusableCard(
			key: Key('deck.${deck.id.value}'),
			onTap: () => onAction(_DeckAction.study),
			child: Padding(
				padding: const EdgeInsets.fromLTRB(16, 14, 8, 16),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						Row(
							crossAxisAlignment: CrossAxisAlignment.start,
							children: [
								Expanded(
									child: Column(
										crossAxisAlignment: CrossAxisAlignment.start,
										children: [
											Container(
												padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
												decoration: BoxDecoration(
													color: badgeBg,
													borderRadius: BorderRadius.circular(8),
												),
												child: Row(
													mainAxisSize: MainAxisSize.min,
													children: [
														Icon(sourceIcon, size: 13, color: badgeFg),
														const SizedBox(width: 4),
														Text(
															source,
															style: theme.textTheme.labelSmall?.copyWith(color: badgeFg, fontWeight: FontWeight.w600),
														),
													],
												),
											),
											const SizedBox(height: 8),
											Text(deck.name, style: theme.textTheme.titleMedium),
										],
									),
								),
								PopupMenuButton<_DeckAction>(
									key: Key('deck.menu.${deck.id.value}'),
									onSelected: onAction,
									icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
									itemBuilder: (_) => [
										PopupMenuItem(
											value: _DeckAction.study,
											child: Row(children: [const Icon(Icons.play_arrow_rounded, size: 20), const SizedBox(width: 10), Text(l10n.deckStudy)]),
										),
										PopupMenuItem(
											value: _DeckAction.browse,
											child: Row(children: [const Icon(Icons.menu_book_outlined, size: 20), const SizedBox(width: 10), Text(l10n.deckBrowse)]),
										),
										if (deck.isContentEditable)
											PopupMenuItem(
												value: _DeckAction.addCard,
												child: Row(children: [const Icon(Icons.add_circle_outline_rounded, size: 20), const SizedBox(width: 10), Text(l10n.deckAddCard)]),
											),
										PopupMenuItem(
											value: _DeckAction.delete,
											child: Row(
												children: [
													Icon(Icons.delete_outline_rounded, size: 20, color: scheme.error),
													const SizedBox(width: 10),
													Text(l10n.deckDelete, style: TextStyle(color: scheme.error)),
												],
											),
										),
									],
								),
							],
						),
						const SizedBox(height: 8),
						Padding(
							padding: const EdgeInsets.only(right: 8),
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Row(
										children: [
											Expanded(
												child: Text(
													l10n.deckCardCounts(mastery.newCount, mastery.learningCount, mastery.youngCount + mastery.matureCount),
													style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
												),
											),
											Text(
												'$percent%',
												style: theme.textTheme.labelMedium?.copyWith(
													color: scheme.primary,
													fontFeatures: const [FontFeature.tabularFigures()],
												),
											),
										],
									),
									const SizedBox(height: 8),
									ClipRRect(
										borderRadius: BorderRadius.circular(999),
										child: LinearProgressIndicator(
											value: mastery.completion,
											minHeight: 7,
											backgroundColor: scheme.surfaceContainerHighest,
										),
									),
								],
							),
						),
					],
				),
			),
		);
	}
}
