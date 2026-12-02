import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/deck/deck_service.dart';
import '../../application/progress/progress_query_service.dart';
import '../../domain/domain.dart' show BattleRules, Deck;
import '../../l10n/generated/app_localizations.dart';
import '../common/adaptive_layout.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import '../common/failure_view.dart';
import '../theme/app_theme.dart';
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
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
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
							child: Padding(
								padding: const EdgeInsets.all(32),
								child: Column(
									mainAxisSize: MainAxisSize.min,
									children: [
										Container(
											width: 72,
											height: 72,
											decoration: BoxDecoration(
												color: theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
												shape: BoxShape.circle,
											),
											child: Icon(Icons.sports_martial_arts_rounded, size: 36, color: theme.colorScheme.primary),
										),
										const SizedBox(height: 16),
										Text(
											l10n.battleNoDecks,
											textAlign: TextAlign.center,
											style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
										),
									],
								),
							),
						),
						LobbyLoaded(:final options) => AdaptiveContent(
							maxWidth: 1040,
							child: ListView(
								padding: EdgeInsets.fromLTRB(AdaptiveLayout.horizontalPadding(context), 8, AdaptiveLayout.horizontalPadding(context), 24),
								children: [
									Container(
										padding: const EdgeInsets.all(16),
										decoration: BoxDecoration(
											gradient: LinearGradient(
												colors: [
													colors.heroStart.withValues(alpha: 0.12),
													colors.heroEnd.withValues(alpha: 0.06),
												],
												begin: Alignment.topLeft,
												end: Alignment.bottomRight,
											),
											borderRadius: BorderRadius.circular(18),
											border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
										),
										child: Row(
											children: [
												Container(
													width: 44,
													height: 44,
													decoration: BoxDecoration(
														color: theme.colorScheme.primary.withValues(alpha: 0.14),
														borderRadius: BorderRadius.circular(13),
													),
													child: Icon(Icons.bolt_rounded, color: theme.colorScheme.primary, size: 24),
												),
												const SizedBox(width: 12),
												Expanded(
													child: Text(
														l10n.battleLobbyHint,
														style: theme.textTheme.bodyMedium?.copyWith(
															color: theme.colorScheme.onSurface,
															height: 1.4,
														),
													),
												),
											],
										),
									),
									const SizedBox(height: 16),
									for (final option in options)
										Padding(
											padding: const EdgeInsets.only(bottom: 12),
											child: _ArenaDeckCard(
												option: option,
												onTap: option.isReady
													? () async {
														final cubit = context.read<BattleLobbyCubit>();
														await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BattlePage(deckId: option.deck.id)));
														await cubit.load();
													}
													: null,
											),
										),
								],
							),
						),
					},
				),
			),
		);
	}
}

class _ArenaDeckCard extends StatelessWidget {
	const _ArenaDeckCard({required this.option, required this.onTap});

	final BattleDeckOption option;
	final VoidCallback? onTap;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final scheme = theme.colorScheme;
		final colors = AppColors.of(context);
		final ready = option.isReady;
		final unlockProgress = (option.learnedCount / BattleRules.minLearnedCards).clamp(0.0, 1.0);

		return FocusableCard(
			key: Key('lobby.${option.deck.id.value}'),
			color: ready ? null : scheme.surfaceContainerLowest,
			onTap: onTap,
			child: Padding(
				padding: const EdgeInsets.all(16),
				child: Row(
					children: [
						Container(
							width: 48,
							height: 48,
							decoration: BoxDecoration(
								color: ready ? scheme.primaryContainer : scheme.surfaceContainerHighest,
								borderRadius: BorderRadius.circular(14),
							),
							child: Icon(
								ready ? Icons.sports_martial_arts_rounded : Icons.lock_outline_rounded,
								color: ready ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
								size: 24,
							),
						),
						const SizedBox(width: 14),
						Expanded(
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Text(
										option.deck.name,
										style: theme.textTheme.titleMedium?.copyWith(
											color: ready ? scheme.onSurface : scheme.onSurfaceVariant,
										),
									),
									const SizedBox(height: 4),
									Text(
										ready
											? l10n.battleDeckReady(option.learnedCount)
											: l10n.battleDeckNotReady(BattleRules.minLearnedCards, option.learnedCount),
										style: theme.textTheme.bodySmall?.copyWith(
											color: ready ? colors.success : scheme.onSurfaceVariant,
											fontWeight: ready ? FontWeight.w600 : FontWeight.w400,
										),
									),
									if (!ready) ...[
										const SizedBox(height: 8),
										ClipRRect(
											borderRadius: BorderRadius.circular(999),
											child: LinearProgressIndicator(
												value: unlockProgress,
												minHeight: 5,
												backgroundColor: scheme.surfaceContainerHighest,
											),
										),
									],
								],
							),
						),
						if (ready) ...[
							const SizedBox(width: 8),
							Icon(Icons.chevron_right_rounded, color: scheme.primary),
						],
					],
				),
			),
		);
	}
}
