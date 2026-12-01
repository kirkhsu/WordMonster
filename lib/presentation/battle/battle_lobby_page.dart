import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/deck/deck_service.dart';
import '../../application/progress/progress_query_service.dart';
import '../../domain/domain.dart' show BattleRules, Deck;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';
import 'battle_page.dart';

/// A deck and how many learned cards it can put into battle (BR-12).
final class BattleDeckOption {
	const BattleDeckOption({required this.deck, required this.learnedCount});

	final Deck deck;
	final int learnedCount;

	bool get isReady => learnedCount >= BattleRules.minLearnedCards;
}

sealed class LobbyState {
	const LobbyState();
}

final class LobbyLoading extends LobbyState {
	const LobbyLoading();
}

final class LobbyLoaded extends LobbyState {
	const LobbyLoaded(this.options);

	final List<BattleDeckOption> options;
}

final class LobbyFailure extends LobbyState {
	const LobbyFailure(this.error);

	final Object error;
}

class BattleLobbyCubit extends Cubit<LobbyState> {
	BattleLobbyCubit({required DeckService decks, required ProgressQueryService progress})
		: _decks = decks,
			_progress = progress,
			super(const LobbyLoading());

	final DeckService _decks;
	final ProgressQueryService _progress;

	Future<void> load() async {
		try {
			emit(LobbyLoaded([
				for (final deck in await _decks.listDecks())
					BattleDeckOption(
						deck: deck,
						learnedCount: await _progress.getMasteryDistribution(deckId: deck.id).then((m) => m.total - m.newCount),
					),
			]));
		} catch (error, stackTrace) {
			reportError('BattleLobbyCubit.load', error, stackTrace);
			emit(LobbyFailure(error));
		}
	}
}

class BattleLobbyPage extends StatelessWidget {
	const BattleLobbyPage({super.key});

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return BlocProvider(
			create: (_) => BattleLobbyCubit(decks: locator(), progress: locator())..load(),
			child: Scaffold(
				appBar: AppBar(title: Text(l10n.battleLobbyTitle)),
				body: BlocBuilder<BattleLobbyCubit, LobbyState>(
					builder: (context, state) => switch (state) {
						LobbyLoading() => const Center(child: CircularProgressIndicator()),
						LobbyFailure(:final error) => FailureView(
							message: ErrorMessages.of(l10n, error),
							onRetry: context.read<BattleLobbyCubit>().load,
						),
						LobbyLoaded(:final options) when options.isEmpty => Center(
							child: Padding(padding: const EdgeInsets.all(32), child: Text(l10n.battleNoDecks, textAlign: TextAlign.center)),
						),
						LobbyLoaded(:final options) => ListView(
							children: [
								Padding(padding: const EdgeInsets.all(16), child: Text(l10n.battleLobbyHint)),
								for (final option in options)
									ListTile(
										key: Key('lobby.${option.deck.id.value}'),
										leading: Icon(option.isReady ? Icons.sports_martial_arts : Icons.lock_outline),
										title: Text(option.deck.name),
										subtitle: Text(option.isReady
											? l10n.battleDeckReady(option.learnedCount)
											: l10n.battleDeckNotReady(BattleRules.minLearnedCards, option.learnedCount)),
										enabled: option.isReady,
										onTap: () async {
											final cubit = context.read<BattleLobbyCubit>();
											await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BattlePage(deckId: option.deck.id)));
											await cubit.load();
										},
									),
							],
						),
					},
				),
			),
		);
	}
}
