import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:material_ui/material_ui.dart' as material show Card;

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/adaptive_layout.dart';
import '../common/error_messages.dart';
import '../common/failure_view.dart';
import '../common/pronounce_button.dart';
import '../theme/app_theme.dart';
import 'study_bloc.dart';

class StudyPage extends StatelessWidget {
	const StudyPage({super.key, required this.queueType, this.deckId});

	final QueueType queueType;
	final DeckId? deckId;

	@override
	Widget build(BuildContext context) {
		return BlocProvider(
			create: (_) => StudyBloc(study: locator(), queueType: queueType, deckId: deckId)..add(const StudyStarted()),
			child: _StudyView(queueType: queueType),
		);
	}
}

class _StudyView extends StatelessWidget {
	const _StudyView({required this.queueType});

	final QueueType queueType;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return Scaffold(
			appBar: AppBar(title: Text(queueType == QueueType.daily ? l10n.studyTitleDaily : l10n.studyTitleWeak)),
			body: SafeArea(
				child: BlocBuilder<StudyBloc, StudyState>(
					builder: (context, state) => switch (state) {
						StudyLoading() => const Center(child: CircularProgressIndicator()),
						StudyFailure(:final error) => FailureView(
							message: ErrorMessages.of(l10n, error),
							onRetry: () => context.read<StudyBloc>().add(const StudyStarted()),
						),
						StudyInProgress() => _CardView(state: state),
						StudyCompleted() => _CompletedView(state: state),
					},
				),
			),
		);
	}
}

class _CardView extends StatelessWidget {
	const _CardView({required this.state});

	final StudyInProgress state;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final scheme = theme.colorScheme;
		final colors = AppColors.of(context);
		final content = state.card.content;
		final bloc = context.read<StudyBloc>();
		final wide = AdaptiveLayout.isWide(context);

		final shortcuts = <ShortcutActivator, VoidCallback>{
			if (!state.revealed) ...{
				const SingleActivator(LogicalKeyboardKey.space): () => bloc.add(const AnswerRevealed()),
				const SingleActivator(LogicalKeyboardKey.enter): () => bloc.add(const AnswerRevealed()),
				const SingleActivator(LogicalKeyboardKey.select): () => bloc.add(const AnswerRevealed()),
			} else ...{
				const SingleActivator(LogicalKeyboardKey.digit1): () => bloc.add(const CardRated(Rating.again)),
				const SingleActivator(LogicalKeyboardKey.digit2): () => bloc.add(const CardRated(Rating.hard)),
				const SingleActivator(LogicalKeyboardKey.digit3): () => bloc.add(const CardRated(Rating.good)),
				const SingleActivator(LogicalKeyboardKey.digit4): () => bloc.add(const CardRated(Rating.easy)),
			},
		};

		return CallbackShortcuts(
			bindings: shortcuts,
			child: Focus(
				autofocus: true,
				child: AdaptiveContent(
					maxWidth: 820,
					child: Padding(
						padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 8, wide ? 28 : 16, wide ? 24 : 16),
						child: Column(
							crossAxisAlignment: CrossAxisAlignment.stretch,
							children: [
								Row(
									children: [
										Container(
											padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
											decoration: BoxDecoration(
												color: scheme.secondaryContainer.withValues(alpha: 0.7),
												borderRadius: BorderRadius.circular(999),
											),
											child: Row(
												mainAxisSize: MainAxisSize.min,
												children: [
													Icon(Icons.layers_outlined, size: 15, color: scheme.onSecondaryContainer),
													const SizedBox(width: 6),
													Text(
														l10n.studyRemaining(state.remaining),
														style: theme.textTheme.labelMedium?.copyWith(
															color: scheme.onSecondaryContainer,
															fontWeight: FontWeight.w600,
														),
													),
												],
											),
										),
									],
								),
								const SizedBox(height: 12),
								Expanded(
									child: material.Card(
										elevation: 0,
										shape: RoundedRectangleBorder(
											borderRadius: BorderRadius.circular(24),
											side: BorderSide(color: colors.cardBorder, width: 1.2),
										),
										clipBehavior: Clip.antiAlias,
										child: Column(
											crossAxisAlignment: CrossAxisAlignment.stretch,
											children: [
												Container(
													height: 5,
													decoration: BoxDecoration(
														gradient: LinearGradient(
															colors: [colors.heroStart, colors.heroEnd],
														),
													),
												),
												Expanded(
													child: LayoutBuilder(
														builder: (context, constraints) => SingleChildScrollView(
															padding: EdgeInsets.symmetric(horizontal: wide ? 40 : 24, vertical: 28),
															child: ConstrainedBox(
																constraints: BoxConstraints(minHeight: (constraints.maxHeight - 56).clamp(0, double.infinity)),
																child: Column(
																	mainAxisAlignment: MainAxisAlignment.center,
																	children: [
																		Text(
																			content.headword,
																			key: const Key('study.headword'),
																			style: (wide ? theme.textTheme.displayMedium : theme.textTheme.displaySmall)?.copyWith(
																				fontWeight: FontWeight.w700,
																				height: 1.15,
																			),
																			textAlign: TextAlign.center,
																		),
																		const SizedBox(height: 12),
																		Row(
																			mainAxisAlignment: MainAxisAlignment.center,
																			mainAxisSize: MainAxisSize.min,
																			children: [
																				if (content.phonetic != null) ...[
																					Flexible(
																						child: Container(
																							padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
																							decoration: BoxDecoration(
																								color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
																								borderRadius: BorderRadius.circular(999),
																							),
																							child: Text(
																								content.phonetic!,
																								style: theme.textTheme.titleSmall?.copyWith(
																									color: scheme.onSurfaceVariant,
																									fontWeight: FontWeight.w500,
																								),
																							),
																						),
																					),
																					const SizedBox(width: 8),
																				],
																				PronounceButton(content: content),
																			],
																		),
																		AnimatedSwitcher(
																			duration: const Duration(milliseconds: 220),
																			switchInCurve: Curves.easeOutCubic,
																			child: state.revealed
																				? Column(
																					key: ValueKey('revealed.${state.card.id.value}'),
																					children: [
																						const Divider(height: 36),
																						if (content.partOfSpeech != null) ...[
																							Container(
																								padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
																								decoration: BoxDecoration(
																									color: scheme.primaryContainer.withValues(alpha: 0.65),
																									borderRadius: BorderRadius.circular(999),
																								),
																								child: Text(
																									content.partOfSpeech!,
																									style: theme.textTheme.labelMedium?.copyWith(
																										color: scheme.onPrimaryContainer,
																										fontWeight: FontWeight.w600,
																									),
																								),
																							),
																							const SizedBox(height: 12),
																						],
																						Text(
																							content.meaningZh,
																							key: const Key('study.meaning'),
																							style: (wide ? theme.textTheme.headlineSmall : theme.textTheme.titleLarge)?.copyWith(height: 1.4),
																							textAlign: TextAlign.center,
																						),
																						if (content.exampleSentence != null) ...[
																							const SizedBox(height: 20),
																							Container(
																								width: double.infinity,
																								padding: const EdgeInsets.all(16),
																								decoration: BoxDecoration(
																									color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
																									borderRadius: BorderRadius.circular(16),
																									border: Border(
																										left: BorderSide(color: scheme.primary, width: 3.5),
																									),
																								),
																								child: Column(
																									children: [
																										Text(
																											content.exampleSentence!,
																											key: const Key('study.example'),
																											style: theme.textTheme.bodyLarge?.copyWith(
																												fontStyle: FontStyle.italic,
																												height: 1.45,
																												color: scheme.onSurfaceVariant,
																											),
																											textAlign: TextAlign.center,
																										),
																										if (PronounceButton.hasSpeakableExample(content)) ...[
																											const SizedBox(height: 8),
																											PronounceButton.example(content: content),
																										],
																									],
																								),
																							),
																						],
																					],
																				)
																				: const SizedBox.shrink(key: ValueKey('hidden')),
																		),
																	],
																),
															),
														),
													),
												),
											],
										),
									),
								),
								const SizedBox(height: 16),
								if (!state.revealed)
									SizedBox(
										height: wide ? 58 : 54,
										child: FilledButton.icon(
											key: const Key('study.reveal'),
											autofocus: wide,
											icon: const Icon(Icons.visibility_rounded, size: 20),
											onPressed: () => bloc.add(const AnswerRevealed()),
											label: Text(l10n.studyShowAnswer),
										),
									)
								else
									Row(
										children: [
											for (final (rating, label, bg, fg, border) in [
												(Rating.again, l10n.ratingAgain, colors.dangerContainer, colors.onDangerContainer, colors.danger),
												(Rating.hard, l10n.ratingHard, colors.warningContainer, colors.onWarningContainer, colors.warning),
												(Rating.good, l10n.ratingGood, colors.successContainer, colors.onSuccessContainer, colors.success),
												(Rating.easy, l10n.ratingEasy, colors.infoContainer, colors.onInfoContainer, colors.info),
											])
												Expanded(
													child: Padding(
														padding: const EdgeInsets.symmetric(horizontal: 4),
														child: SizedBox(
															height: wide ? 58 : 54,
															child: FilledButton.tonal(
																key: Key('study.rate.${rating.name}'),
																autofocus: wide && rating == Rating.good,
																style: FilledButton.styleFrom(
																	backgroundColor: bg,
																	foregroundColor: fg,
																	padding: const EdgeInsets.symmetric(horizontal: 4),
																	shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
																).copyWith(
																	side: WidgetStateProperty.resolveWith((states) {
																		if (states.contains(WidgetState.focused)) {
																			return BorderSide(color: border, width: 2.5);
																		}
																		return BorderSide(color: border.withValues(alpha: 0.35));
																	}),
																),
																onPressed: () => bloc.add(CardRated(rating)),
																child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
															),
														),
													),
												),
										],
									),
							],
						),
					),
				),
			),
		);
	}
}

class _CompletedView extends StatelessWidget {
	const _CompletedView({required this.state});

	final StudyCompleted state;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final colors = AppColors.of(context);
		final empty = state.reviewed == 0;

		return Center(
			child: SingleChildScrollView(
				padding: const EdgeInsets.all(24),
				child: ConstrainedBox(
					constraints: const BoxConstraints(maxWidth: 440),
					child: Column(
						mainAxisSize: MainAxisSize.min,
						crossAxisAlignment: CrossAxisAlignment.stretch,
						children: [
							Center(
								child: Container(
									width: 96,
									height: 96,
									decoration: BoxDecoration(
										color: empty ? theme.colorScheme.surfaceContainerHighest : colors.successContainer,
										shape: BoxShape.circle,
									),
									child: Icon(
										empty ? Icons.check_circle_outline_rounded : Icons.celebration_rounded,
										size: 48,
										color: empty ? theme.colorScheme.onSurfaceVariant : colors.success,
									),
								),
							),
							const SizedBox(height: 20),
							if (empty)
								Text(l10n.studyNothingToReview, style: theme.textTheme.titleMedium, textAlign: TextAlign.center)
							else ...[
								Text(l10n.studyCompletedTitle, style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
								const SizedBox(height: 12),
								material.Card(
									child: Padding(
										padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
										child: Text(
											l10n.studyCompletedSummary(state.reviewed, state.correct),
											key: const Key('study.summary'),
											textAlign: TextAlign.center,
											style: theme.textTheme.titleMedium,
										),
									),
								),
							],
							if (state.dailyQueueFinished) ...[
								const SizedBox(height: 12),
								Container(
									padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
									decoration: BoxDecoration(
										color: colors.streakContainer,
										borderRadius: BorderRadius.circular(14),
										border: Border.all(color: colors.streak.withValues(alpha: 0.3)),
									),
									child: Row(
										mainAxisAlignment: MainAxisAlignment.center,
										children: [
											Icon(Icons.auto_awesome_rounded, size: 18, color: colors.streak),
											const SizedBox(width: 8),
											Flexible(
												child: Text(
													l10n.studyDailyBonus,
													textAlign: TextAlign.center,
													style: theme.textTheme.bodyMedium?.copyWith(
														color: colors.streak,
														fontWeight: FontWeight.w600,
													),
												),
											),
										],
									),
								),
							],
							const SizedBox(height: 28),
							FilledButton(
								autofocus: true,
								onPressed: () => Navigator.of(context).pop(),
								child: Text(l10n.studyBackHome),
							),
						],
					),
				),
			),
		);
	}
}
