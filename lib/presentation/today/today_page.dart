import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/progress/progress_query_service.dart';
import '../../domain/domain.dart' show QueueType;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/failure_view.dart';
import '../settings/settings_page.dart';
import '../study/study_page.dart';
import 'today_cubit.dart';

class TodayPage extends StatelessWidget {
	const TodayPage({super.key});

	@override
	Widget build(BuildContext context) {
		return BlocProvider(
			create: (_) => TodayCubit(study: locator(), progress: locator())..load(),
			child: const _TodayView(),
		);
	}
}

class _TodayView extends StatelessWidget {
	const _TodayView();

	Future<void> _openStudy(BuildContext context, QueueType type) async {
		final cubit = context.read<TodayCubit>();
		await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StudyPage(queueType: type)));
		await cubit.load();
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return Scaffold(
			appBar: AppBar(
				title: Text(l10n.todayTitle),
				actions: [
					IconButton(
						key: const Key('today.settings'),
						tooltip: l10n.settingsTitle,
						icon: const Icon(Icons.settings_outlined),
						onPressed: () async {
							final cubit = context.read<TodayCubit>();
							await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
							await cubit.load();
						},
					),
				],
			),
			body: BlocBuilder<TodayCubit, TodayState>(
				builder: (context, state) => switch (state) {
					TodayLoading() => const Center(child: CircularProgressIndicator()),
					TodayFailure(:final error) => FailureView(
						message: ErrorMessages.of(l10n, error),
						onRetry: context.read<TodayCubit>().load,
					),
					TodayLoaded(:final overview, :final summary) => ListView(
						padding: const EdgeInsets.all(16),
						children: [
							_LevelCard(summary: summary),
							const SizedBox(height: 16),
							Row(
								children: [
									Expanded(child: _Stat(label: l10n.todayDueCount, value: '${overview.dueCount}')),
									Expanded(child: _Stat(label: l10n.todayNewCount, value: '${overview.newAvailable}')),
									Expanded(child: _Stat(label: l10n.todayReviewedCount, value: '${summary.today.reviewCount}')),
								],
							),
							const SizedBox(height: 24),
							if (overview.hasWork)
								FilledButton.icon(
									key: const Key('today.startDaily'),
									icon: const Icon(Icons.play_arrow),
									label: Text(l10n.todayStartDaily),
									onPressed: () => _openStudy(context, QueueType.daily),
								)
							else
								Text(l10n.todayAllDone, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
							const SizedBox(height: 12),
							OutlinedButton.icon(
								key: const Key('today.startWeak'),
								icon: const Icon(Icons.fitness_center),
								label: Text(l10n.todayStartWeak),
								onPressed: () => _openStudy(context, QueueType.weak),
							),
						],
					),
				},
			),
		);
	}
}

class _LevelCard extends StatelessWidget {
	const _LevelCard({required this.summary});

	final ProgressSummary summary;

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final into = summary.expIntoLevel;
		final toNext = summary.expToNextLevel;
		final total = into + toNext;
		return Card(
			child: Padding(
				padding: const EdgeInsets.all(16),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						Row(
							children: [
								Text(l10n.todayLevel(summary.level.value), style: theme.textTheme.headlineSmall),
								const Spacer(),
								const Icon(Icons.local_fire_department),
								const SizedBox(width: 4),
								Text('${l10n.todayStreak} ${l10n.todayStreakDays(summary.currentStreak)}'),
							],
						),
						const SizedBox(height: 12),
						LinearProgressIndicator(value: total == 0 ? 1 : into / total),
						const SizedBox(height: 8),
						Text(l10n.todayExpToNext(toNext), style: theme.textTheme.bodySmall),
					],
				),
			),
		);
	}
}

class _Stat extends StatelessWidget {
	const _Stat({required this.label, required this.value});

	final String label;
	final String value;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		return Column(
			children: [
				Text(value, style: theme.textTheme.headlineMedium),
				Text(label, style: theme.textTheme.bodySmall),
			],
		);
	}
}
