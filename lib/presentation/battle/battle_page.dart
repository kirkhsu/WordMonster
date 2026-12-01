import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart' show BattleStatus, DeckId, HitPoints, QuestionDirection;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/failure_view.dart';
import '../monster/monster_avatar.dart';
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
		final cubit = context.read<BattleCubit>();
		final question = state.question;
		final outcome = state.outcome;

		return ListView(
			padding: const EdgeInsets.all(16),
			children: [
				Text(l10n.battleQuestionProgress(state.questionNumber, state.questionCount), style: theme.textTheme.labelLarge),
				const SizedBox(height: 8),
				Center(
					child: _Shake(
						trigger: state.enemyHp.current,
						child: MonsterAvatar(species: state.enemy, size: 140),
					),
				),
				_HpBar(label: l10n.battleEnemyHp(state.enemy.name), hp: state.enemyHp, key: const Key('battle.enemyHp')),
				const SizedBox(height: 8),
				_Hearts(label: l10n.battleYourHp, hp: state.learnerHp),
				const Divider(height: 32),
				Text(
					question.direction == QuestionDirection.enToZh ? l10n.battlePromptEnToZh : l10n.battlePromptZhToEn,
					style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
					textAlign: TextAlign.center,
				),
				const SizedBox(height: 8),
				Text(question.prompt, key: const Key('battle.prompt'), style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
				const SizedBox(height: 16),
				for (var i = 0; i < question.options.length; i++)
					Padding(
						padding: const EdgeInsets.symmetric(vertical: 4),
						child: _OptionButton(
							key: Key('battle.option.$i'),
							text: question.options[i],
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
				if (outcome != null) ...[
					const SizedBox(height: 12),
					Text(
						outcome.isCorrect ? l10n.battleCorrect : l10n.battleWrong,
						key: const Key('battle.feedback'),
						textAlign: TextAlign.center,
						style: theme.textTheme.titleMedium,
					),
					const SizedBox(height: 12),
					FilledButton(
						key: const Key('battle.next'),
						onPressed: cubit.next,
						child: Text(outcome.status == BattleStatus.inProgress ? l10n.battleNext : l10n.battleSeeResult),
					),
				],
			],
		);
	}
}

/// Answer option. After answering, the correct option shows a check and the
/// wrong pick a cross, so feedback never relies on color alone.
class _OptionButton extends StatelessWidget {
	const _OptionButton({super.key, required this.text, required this.mark, required this.onPressed});

	final String text;

	/// true = correct answer, false = the learner's wrong pick, null = neutral.
	final bool? mark;
	final VoidCallback? onPressed;

	@override
	Widget build(BuildContext context) {
		final scheme = Theme.of(context).colorScheme;
		final (Color? background, Color? foreground, IconData? icon) = switch (mark) {
			true => (scheme.primaryContainer, scheme.onPrimaryContainer, Icons.check_circle),
			false => (scheme.errorContainer, scheme.onErrorContainer, Icons.cancel),
			null => (null, null, null),
		};
		return OutlinedButton.icon(
			onPressed: onPressed,
			style: OutlinedButton.styleFrom(
				backgroundColor: background,
				foregroundColor: foreground,
				disabledForegroundColor: foreground,
				padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
				alignment: Alignment.centerLeft,
			),
			icon: icon == null ? const SizedBox(width: 24) : Icon(icon),
			label: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
		);
	}
}

class _HpBar extends StatelessWidget {
	const _HpBar({super.key, required this.label, required this.hp});

	final String label;
	final HitPoints hp;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
			children: [
				Text('$label  ${hp.current}/${hp.max}', style: theme.textTheme.bodySmall),
				const SizedBox(height: 4),
				ClipRRect(
					borderRadius: BorderRadius.circular(4),
					child: LinearProgressIndicator(value: hp.current / hp.max, minHeight: 10),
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
		final scheme = Theme.of(context).colorScheme;
		return Semantics(
			label: '$label ${hp.current}/${hp.max}',
			child: Row(
				children: [
					Text(label, style: Theme.of(context).textTheme.bodySmall),
					const SizedBox(width: 8),
					for (var i = 0; i < hp.max; i++)
						Icon(i < hp.current ? Icons.favorite : Icons.favorite_border, color: scheme.error, size: 20),
				],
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
		final title = switch (state.result) {
			BattleStatus.won => l10n.battleWon,
			BattleStatus.lost => l10n.battleLost,
			_ => l10n.battleEscaped,
		};
		return ListView(
			padding: const EdgeInsets.all(24),
			children: [
				Center(child: MonsterAvatar(species: state.enemy, size: 160)),
				const SizedBox(height: 16),
				Text(title, key: const Key('battle.result'), style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
				const SizedBox(height: 8),
				Text(l10n.battleScore(state.correctCount, state.answeredCount), textAlign: TextAlign.center),
				if (state.result == BattleStatus.won) ...[
					const SizedBox(height: 8),
					Text(
						state.newlyCaptured ? l10n.battleCaptured(state.enemy.name) : l10n.battleMonsterGrew(state.enemy.name),
						key: const Key('battle.capture'),
						textAlign: TextAlign.center,
						style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary),
					),
				],
				const SizedBox(height: 24),
				FilledButton(key: const Key('battle.again'), onPressed: context.read<BattleCubit>().start, child: Text(l10n.battleAgain)),
				const SizedBox(height: 8),
				OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.battleLeave)),
			],
		);
	}
}
