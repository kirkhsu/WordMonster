import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart' show BattleStatus, DeckId, HitPoints, QuestionDirection;
import '../../l10n/generated/app_localizations.dart';
import '../common/adaptive_layout.dart';
import '../common/error_messages.dart';
import '../common/failure_view.dart';
import '../monster/monster_avatar.dart';
import '../theme/app_theme.dart';
import 'battle_cubit.dart';

class BattlePage extends StatelessWidget {
	const BattlePage({super.key, required this.deckId});

	final DeckId deckId;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return BlocProvider(
			create: (_) => BattleCubit(battle: locator(), collection: locator(), deckId: deckId)..start(),
			child: Scaffold(
				appBar: AppBar(title: Text(l10n.battleTitle)),
				body: SafeArea(
					child: BlocBuilder<BattleCubit, BattleViewState>(
						builder: (context, state) => switch (state) {
							BattleLoading() => const Center(child: CircularProgressIndicator()),
							BattleError(:final error) => FailureView(
								message: ErrorMessages.of(l10n, error),
								onRetry: context.read<BattleCubit>().start,
							),
							BattleAsking() => _AskingView(state: state),
							BattleOver() => _ResultView(state: state),
						},
					),
				),
			),
		);
	}
}

class _AskingView extends StatelessWidget {
	const _AskingView({required this.state});

	final BattleAsking state;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final scheme = theme.colorScheme;
		final colors = AppColors.of(context);
		final cubit = context.read<BattleCubit>();
		final question = state.question;
		final outcome = state.outcome;
		final rarityColor = colors.rarityColor(state.enemy.rarity);
		final wide = AdaptiveLayout.isWide(context);

		final hudRow = Row(
			children: [
				Container(
					padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
					decoration: BoxDecoration(
						color: scheme.secondaryContainer.withValues(alpha: 0.7),
						borderRadius: BorderRadius.circular(999),
					),
					child: Text(
						l10n.battleQuestionProgress(state.questionNumber, state.questionCount),
						style: theme.textTheme.labelMedium?.copyWith(
							color: scheme.onSecondaryContainer,
							fontWeight: FontWeight.w700,
						),
					),
				),
				const Spacer(),
				_Hearts(label: l10n.battleYourHp, hp: state.learnerHp),
			],
		);

		final arenaStage = Container(
			padding: EdgeInsets.fromLTRB(16, wide ? 24 : 14, 16, wide ? 20 : 14),
			decoration: BoxDecoration(
				gradient: RadialGradient(
					center: const Alignment(0, -0.25),
					radius: 1.15,
					colors: [
						rarityColor.withValues(alpha: 0.16),
						scheme.surfaceContainerLow,
					],
				),
				borderRadius: BorderRadius.circular(22),
				border: Border.all(color: rarityColor.withValues(alpha: 0.3)),
			),
			child: Column(
				mainAxisAlignment: MainAxisAlignment.center,
				children: [
					_Shake(
						trigger: state.enemyHp.current,
						child: MonsterAvatar(species: state.enemy, size: wide ? 184 : 124),
					),
					SizedBox(height: wide ? 16 : 8),
					_HpBar(
						label: l10n.battleEnemyHp(state.enemy.name),
						hp: state.enemyHp,
						barColor: rarityColor,
						key: const Key('battle.enemyHp'),
					),
				],
			),
		);

		final promptCard = Card(
			child: Padding(
				padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 18, vertical: wide ? 20 : 16),
				child: Column(
					children: [
						Container(
							padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
							decoration: BoxDecoration(
								color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
								borderRadius: BorderRadius.circular(999),
							),
							child: Text(
								question.direction == QuestionDirection.enToZh ? l10n.battlePromptEnToZh : l10n.battlePromptZhToEn,
								style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
								textAlign: TextAlign.center,
							),
						),
						const SizedBox(height: 10),
						Text(
							question.prompt,
							key: const Key('battle.prompt'),
							style: wide ? theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700) : theme.textTheme.headlineMedium,
							textAlign: TextAlign.center,
						),
					],
				),
			),
		);

		final optionsList = [
			for (var i = 0; i < question.options.length; i++)
				Padding(
					padding: const EdgeInsets.symmetric(vertical: 4),
					child: _OptionButton(
						key: Key('battle.option.$i'),
						index: i,
						text: question.options[i],
						autofocus: wide && outcome == null && i == 0,
						mark: outcome == null
							? null
							: i == outcome.correctIndex
								? true
								: i == state.selectedIndex
									? false
									: null,
						onPressed: outcome == null ? () => cubit.answer(i) : null,
					),
				),
		];

		final feedbackWidgets = [
			if (outcome != null) ...[
				const SizedBox(height: 12),
				Container(
					padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
					decoration: BoxDecoration(
						color: outcome.isCorrect ? colors.successContainer : colors.dangerContainer,
						borderRadius: BorderRadius.circular(14),
						border: Border.all(
							color: (outcome.isCorrect ? colors.success : colors.danger).withValues(alpha: 0.35),
						),
					),
					child: Row(
						mainAxisAlignment: MainAxisAlignment.center,
						children: [
							Icon(
								outcome.isCorrect ? Icons.bolt_rounded : Icons.heart_broken_rounded,
								size: 20,
								color: outcome.isCorrect ? colors.onSuccessContainer : colors.onDangerContainer,
							),
							const SizedBox(width: 8),
							Flexible(
								child: Text(
									outcome.isCorrect ? l10n.battleCorrect : l10n.battleWrong,
									key: const Key('battle.feedback'),
									textAlign: TextAlign.center,
									style: theme.textTheme.titleSmall?.copyWith(
										color: outcome.isCorrect ? colors.onSuccessContainer : colors.onDangerContainer,
										fontWeight: FontWeight.w700,
									),
								),
							),
						],
					),
				),
				const SizedBox(height: 12),
				SizedBox(
					height: 52,
					child: FilledButton.icon(
						key: const Key('battle.next'),
						autofocus: wide,
						onPressed: cubit.next,
						icon: Icon(outcome.status == BattleStatus.inProgress ? Icons.arrow_forward_rounded : Icons.flag_rounded, size: 20),
						label: Text(outcome.status == BattleStatus.inProgress ? l10n.battleNext : l10n.battleSeeResult),
					),
				),
			],
		];

		final shortcuts = <ShortcutActivator, VoidCallback>{
			if (outcome == null) ...{
				for (var i = 0; i < question.options.length && i < 4; i++)
					SingleActivator(_digitKeys[i]): () => cubit.answer(i),
			} else ...{
				const SingleActivator(LogicalKeyboardKey.enter): cubit.next,
				const SingleActivator(LogicalKeyboardKey.space): cubit.next,
				const SingleActivator(LogicalKeyboardKey.select): cubit.next,
			},
		};

		return CallbackShortcuts(
			bindings: shortcuts,
			child: Focus(
				autofocus: true,
				child: wide
					? AdaptiveContent(
						maxWidth: 1120,
						child: SingleChildScrollView(
							padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
							child: Row(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Expanded(
										flex: 5,
										child: Column(
											crossAxisAlignment: CrossAxisAlignment.stretch,
											children: [
												hudRow,
												const SizedBox(height: 14),
												arenaStage,
											],
										),
									),
									const SizedBox(width: 24),
									Expanded(
										flex: 7,
										child: Column(
											crossAxisAlignment: CrossAxisAlignment.stretch,
											children: [
												promptCard,
												const SizedBox(height: 12),
												...optionsList,
												...feedbackWidgets,
											],
										),
									),
								],
							),
						),
					)
					: ListView(
						padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
						children: [
							hudRow,
							const SizedBox(height: 12),
							arenaStage,
							const SizedBox(height: 14),
							promptCard,
							const SizedBox(height: 12),
							...optionsList,
							...feedbackWidgets,
						],
					),
			),
		);
	}

	static const _digitKeys = [
		LogicalKeyboardKey.digit1,
		LogicalKeyboardKey.digit2,
		LogicalKeyboardKey.digit3,
		LogicalKeyboardKey.digit4,
	];
}

/// Answer option. After answering, the correct option shows a check and the
/// wrong pick a cross, so feedback never relies on color alone.
class _OptionButton extends StatelessWidget {
	const _OptionButton({
		super.key,
		required this.index,
		required this.text,
		required this.mark,
		required this.onPressed,
		this.autofocus = false,
	});

	final int index;
	final String text;

	/// true = correct answer, false = the learner's wrong pick, null = neutral.
	final bool? mark;
	final VoidCallback? onPressed;
	final bool autofocus;

	static const _letters = ['A', 'B', 'C', 'D'];

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		final scheme = theme.colorScheme;
		final colors = AppColors.of(context);
		final (Color background, Color foreground, Color borderColor, IconData? icon) = switch (mark) {
			true => (colors.successContainer, colors.onSuccessContainer, colors.success, Icons.check_circle),
			false => (colors.dangerContainer, colors.onDangerContainer, colors.danger, Icons.cancel),
			null => (scheme.surface, scheme.onSurface, colors.cardBorder, null),
		};

		return OutlinedButton(
			autofocus: autofocus,
			onPressed: onPressed,
			style: OutlinedButton.styleFrom(
				backgroundColor: background,
				foregroundColor: foreground,
				disabledBackgroundColor: mark == null ? scheme.surfaceContainerLowest : background,
				disabledForegroundColor: mark == null ? scheme.onSurfaceVariant : foreground,
				padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
				shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
				alignment: Alignment.centerLeft,
			).copyWith(
				side: WidgetStateProperty.resolveWith((states) {
					if (states.contains(WidgetState.focused)) {
						return BorderSide(color: scheme.primary, width: 2.5);
					}
					return BorderSide(color: borderColor, width: mark == null ? 1.1 : 1.6);
				}),
			),
			child: Row(
				children: [
					if (icon != null)
						Icon(icon, size: 24, color: foreground)
					else
						Container(
							width: 26,
							height: 26,
							alignment: Alignment.center,
							decoration: BoxDecoration(
								color: scheme.surfaceContainerHighest.withValues(alpha: 0.75),
								borderRadius: BorderRadius.circular(8),
							),
							child: Text(
								index < _letters.length ? _letters[index] : '${index + 1}',
								style: theme.textTheme.labelMedium?.copyWith(
									color: scheme.onSurfaceVariant,
									fontWeight: FontWeight.w700,
								),
							),
						),
					const SizedBox(width: 12),
					Expanded(
						child: Text(
							text,
							maxLines: 2,
							overflow: TextOverflow.ellipsis,
							style: theme.textTheme.bodyLarge?.copyWith(
								fontWeight: mark == null ? FontWeight.w500 : FontWeight.w700,
								color: mark == null ? null : foreground,
							),
						),
					),
				],
			),
		);
	}
}

class _HpBar extends StatelessWidget {
	const _HpBar({super.key, required this.label, required this.hp, required this.barColor});

	final String label;
	final HitPoints hp;
	final Color barColor;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		final ratio = hp.max == 0 ? 0.0 : (hp.current / hp.max).clamp(0.0, 1.0);
		return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
			children: [
				Row(
					children: [
						Expanded(
							child: Text(
								label,
								style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
								overflow: TextOverflow.ellipsis,
							),
						),
						Text(
							'${hp.current}/${hp.max}',
							style: theme.textTheme.labelMedium?.copyWith(
								color: theme.colorScheme.onSurfaceVariant,
								fontFeatures: const [FontFeature.tabularFigures()],
							),
						),
					],
				),
				const SizedBox(height: 6),
				ClipRRect(
					borderRadius: BorderRadius.circular(999),
					child: TweenAnimationBuilder<double>(
						tween: Tween<double>(end: ratio),
						duration: const Duration(milliseconds: 280),
						curve: Curves.easeOutCubic,
						builder: (context, value, _) => LinearProgressIndicator(
							value: value,
							minHeight: 10,
							backgroundColor: theme.colorScheme.surfaceContainerHighest,
							valueColor: AlwaysStoppedAnimation<Color>(barColor),
						),
					),
				),
			],
		);
	}
}

class _Hearts extends StatelessWidget {
	const _Hearts({required this.label, required this.hp});

	final String label;
	final HitPoints hp;

	@override
	Widget build(BuildContext context) {
		final colors = AppColors.of(context);
		return Semantics(
			label: '$label ${hp.current}/${hp.max}',
			child: Container(
				padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
				decoration: BoxDecoration(
					color: colors.dangerContainer.withValues(alpha: 0.7),
					borderRadius: BorderRadius.circular(999),
				),
				child: Row(
					mainAxisSize: MainAxisSize.min,
					children: [
						for (var i = 0; i < hp.max; i++)
							Padding(
								padding: const EdgeInsets.symmetric(horizontal: 1.5),
								child: Icon(
									i < hp.current ? Icons.favorite_rounded : Icons.favorite_border_rounded,
									color: colors.danger,
									size: 18,
								),
							),
					],
				),
			),
		);
	}
}

/// Shakes its child horizontally whenever [trigger] changes (enemy hit).
class _Shake extends StatelessWidget {
	const _Shake({required this.trigger, required this.child});

	final int trigger;
	final Widget child;

	@override
	Widget build(BuildContext context) {
		return TweenAnimationBuilder<double>(
			key: ValueKey(trigger),
			tween: Tween(begin: 0, end: 1),
			duration: const Duration(milliseconds: 350),
			builder: (context, t, child) => Transform.translate(
				offset: Offset(math.sin(t * math.pi * 6) * 8 * (1 - t), 0),
				child: child,
			),
			child: child,
		);
	}
}

class _ResultView extends StatelessWidget {
	const _ResultView({required this.state});

	final BattleOver state;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		final won = state.result == BattleStatus.won;
		final title = switch (state.result) {
			BattleStatus.won => l10n.battleWon,
			BattleStatus.lost => l10n.battleLost,
			_ => l10n.battleEscaped,
		};
		final accent = won ? colors.success : state.result == BattleStatus.lost ? colors.danger : colors.warning;
		final container = won ? colors.successContainer : state.result == BattleStatus.lost ? colors.dangerContainer : colors.warningContainer;

		return AdaptiveContent(
			maxWidth: 540,
			child: ListView(
				padding: const EdgeInsets.all(24),
				children: [
					Container(
						padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
						decoration: BoxDecoration(
							gradient: RadialGradient(
								center: const Alignment(0, -0.35),
								radius: 1.1,
								colors: [
									accent.withValues(alpha: 0.16),
									theme.colorScheme.surfaceContainerLow,
								],
							),
							borderRadius: BorderRadius.circular(24),
							border: Border.all(color: accent.withValues(alpha: 0.3)),
						),
						child: Column(
							children: [
								MonsterAvatar(species: state.enemy, size: 156),
								const SizedBox(height: 16),
								Container(
									padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
									decoration: BoxDecoration(
										color: container,
										borderRadius: BorderRadius.circular(999),
									),
									child: Text(
										title,
										key: const Key('battle.result'),
										style: theme.textTheme.headlineSmall?.copyWith(color: accent),
										textAlign: TextAlign.center,
									),
								),
								const SizedBox(height: 12),
								Text(
									l10n.battleScore(state.correctCount, state.answeredCount),
									textAlign: TextAlign.center,
									style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
								),
								if (won) ...[
									const SizedBox(height: 14),
									Container(
										padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
										decoration: BoxDecoration(
											color: colors.streakContainer,
											borderRadius: BorderRadius.circular(14),
											border: Border.all(color: colors.streak.withValues(alpha: 0.3)),
										),
										child: Row(
											mainAxisSize: MainAxisSize.min,
											children: [
												Icon(Icons.auto_awesome_rounded, size: 18, color: colors.streak),
												const SizedBox(width: 6),
												Flexible(
													child: Text(
														state.newlyCaptured ? l10n.battleCaptured(state.enemy.name) : l10n.battleMonsterGrew(state.enemy.name),
														key: const Key('battle.capture'),
														textAlign: TextAlign.center,
														style: theme.textTheme.titleSmall?.copyWith(color: colors.streak, fontWeight: FontWeight.w700),
													),
												),
											],
										),
									),
								],
							],
						),
					),
					const SizedBox(height: 24),
					SizedBox(
						height: 54,
						child: FilledButton.icon(
							key: const Key('battle.again'),
							autofocus: true,
							onPressed: context.read<BattleCubit>().start,
							icon: const Icon(Icons.replay_rounded, size: 20),
							label: Text(l10n.battleAgain),
						),
					),
					const SizedBox(height: 10),
					SizedBox(
						height: 50,
						child: OutlinedButton(
							onPressed: () => Navigator.of(context).pop(),
							child: Text(l10n.battleLeave),
						),
					),
				],
			),
		);
	}
}
