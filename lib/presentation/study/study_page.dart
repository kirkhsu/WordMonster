import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:material_ui/material_ui.dart' as material show Card;

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/failure_view.dart';
import '../common/pronounce_button.dart';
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
		final content = state.card.content;
		final bloc = context.read<StudyBloc>();
		return Padding(
			padding: const EdgeInsets.all(16),
			child: Column(
				crossAxisAlignment: CrossAxisAlignment.stretch,
				children: [
					Text(l10n.studyRemaining(state.remaining), style: theme.textTheme.labelLarge),
					const SizedBox(height: 8),
					Expanded(
						child: material.Card(
							child: SingleChildScrollView(
								padding: const EdgeInsets.all(24),
								child: Column(
									children: [
										Text(content.headword, key: const Key('study.headword'), style: theme.textTheme.displaySmall, textAlign: TextAlign.center),
										PronounceButton(content: content),
										if (content.phonetic != null) Text(content.phonetic!, style: theme.textTheme.titleMedium),
										if (state.revealed) ...[
											const Divider(height: 32),
											if (content.partOfSpeech != null) Chip(label: Text(content.partOfSpeech!)),
											Text(content.meaningZh, key: const Key('study.meaning'), style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
											if (content.exampleSentence != null) ...[
												const SizedBox(height: 16),
												Text(content.exampleSentence!, key: const Key('study.example'), style: theme.textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic), textAlign: TextAlign.center),
												if (PronounceButton.hasSpeakableExample(content)) PronounceButton.example(content: content),
											],
										],
									],
								),
							),
						),
					),
					const SizedBox(height: 16),
					if (!state.revealed)
						FilledButton(
							key: const Key('study.reveal'),
							onPressed: () => bloc.add(const AnswerRevealed()),
							child: Text(l10n.studyShowAnswer),
						)
					else
						Row(
							children: [
								for (final (rating, label) in [
									(Rating.again, l10n.ratingAgain),
									(Rating.hard, l10n.ratingHard),
									(Rating.good, l10n.ratingGood),
									(Rating.easy, l10n.ratingEasy),
								])
									Expanded(
										child: Padding(
											padding: const EdgeInsets.symmetric(horizontal: 4),
											child: FilledButton.tonal(
												key: Key('study.rate.${rating.name}'),
												onPressed: () => bloc.add(CardRated(rating)),
												child: Text(label),
											),
										),
									),
							],
						),
				],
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
		return Center(
			child: Padding(
				padding: const EdgeInsets.all(24),
				child: Column(
					mainAxisSize: MainAxisSize.min,
					children: [
						const Icon(Icons.celebration, size: 64),
						const SizedBox(height: 16),
						if (state.reviewed == 0)
							Text(l10n.studyNothingToReview, style: theme.textTheme.titleMedium, textAlign: TextAlign.center)
						else ...[
							Text(l10n.studyCompletedTitle, style: theme.textTheme.headlineMedium),
							const SizedBox(height: 8),
							Text(l10n.studyCompletedSummary(state.reviewed, state.correct), key: const Key('study.summary')),
						],
						if (state.dailyQueueFinished) ...[
							const SizedBox(height: 8),
							Text(l10n.studyDailyBonus, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
						],
						const SizedBox(height: 24),
						FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.studyBackHome)),
					],
				),
			),
		);
	}
}
