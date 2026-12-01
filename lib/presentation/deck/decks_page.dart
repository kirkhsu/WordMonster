import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart' show DeckSource, QueueType;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';
import '../import/import_page.dart';
import '../study/study_page.dart';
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
		return Scaffold(
			appBar: AppBar(
				title: Text(l10n.decksTitle),
				actions: [
					IconButton(
						key: const Key('decks.create'),
						tooltip: l10n.deckCreate,
						icon: const Icon(Icons.create_new_folder_outlined),
						onPressed: () => _createDeck(context),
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
							child: Text(l10n.decksEmpty, textAlign: TextAlign.center),
						),
					),
					DeckListLoaded(:final decks) => ListView.separated(
						padding: const EdgeInsets.only(bottom: 96),
						itemCount: decks.length,
						separatorBuilder: (_, __) => const Divider(height: 1),
						itemBuilder: (context, index) => _DeckTile(
							overview: decks[index],
							onAction: (action) => _onAction(context, decks[index], action),
						),
					),
				},
			),
		);
	}
}

class _DeckTile extends StatelessWidget {
	const _DeckTile({required this.overview, required this.onAction});

	final DeckOverview overview;
	final ValueChanged<_DeckAction> onAction;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final deck = overview.deck;
		final mastery = overview.mastery;
		final source = switch (deck.source) {
			DeckSource.builtIn => l10n.deckSourceBuiltIn,
			DeckSource.ankiImport => l10n.deckSourceImported,
			DeckSource.userCreated => l10n.deckSourceUser,
		};
		return ListTile(
			key: Key('deck.${deck.id.value}'),
			title: Text(deck.name),
			subtitle: Column(
				crossAxisAlignment: CrossAxisAlignment.start,
				children: [
					Text('$source・${l10n.deckCardCounts(mastery.newCount, mastery.learningCount, mastery.youngCount + mastery.matureCount)}'),
					const SizedBox(height: 6),
					LinearProgressIndicator(value: mastery.completion),
				],
			),
			onTap: () => onAction(_DeckAction.study),
			trailing: PopupMenuButton<_DeckAction>(
				key: Key('deck.menu.${deck.id.value}'),
				onSelected: onAction,
				itemBuilder: (_) => [
					PopupMenuItem(value: _DeckAction.study, child: Text(l10n.deckStudy)),
					PopupMenuItem(value: _DeckAction.browse, child: Text(l10n.deckBrowse)),
					if (deck.isContentEditable) PopupMenuItem(value: _DeckAction.addCard, child: Text(l10n.deckAddCard)),
					PopupMenuItem(value: _DeckAction.delete, child: Text(l10n.deckDelete)),
				],
			),
		);
	}
}
