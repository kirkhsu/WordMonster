import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart' show StudyDay;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/failure_view.dart';
import 'charts.dart';
import 'progress_cubit.dart';

class ProgressPage extends StatelessWidget {
	const ProgressPage({super.key});

	@override
	Widget build(BuildContext context) {
		return BlocProvider(
			create: (_) => ProgressCubit(progress: locator(), clock: locator())..load(),
			child: const _ProgressView(),
		);
	}
}

class _ProgressView extends StatelessWidget {
	const _ProgressView();

	static String _shortDate(StudyDay day) => '${day.date.month}/${day.date.day}';

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return Scaffold(
			appBar: AppBar(title: Text(l10n.progressTitle)),
			body: BlocBuilder<ProgressCubit, ProgressState>(
				builder: (context, state) => switch (state) {
					ProgressLoading() => const Center(child: CircularProgressIndicator()),
					ProgressFailure(:final error) => FailureView(
						message: ErrorMessages.of(l10n, error),
						onRetry: context.read<ProgressCubit>().load,
					),
					ProgressLoaded() => _loaded(context, state),
				},
			),
		);
	}

	Widget _loaded(BuildContext context, ProgressLoaded state) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		final summary = state.summary;
		final mastery = state.mastery;
		final ramp = ChartColors.masteryRamp(theme.brightness);

		final forecast = [
			for (final entry in state.forecast)
				BarDatum(label: _shortDate(entry.day), value: entry.dueCount, tooltip: l10n.progressBarTooltip(_shortDate(entry.day), entry.dueCount)),
		];
		final history = [
			for (final activity in state.history)
				BarDatum(label: _shortDate(activity.day), value: activity.reviewCount, tooltip: l10n.progressBarTooltip(_shortDate(activity.day), activity.reviewCount)),
		];

		Widget section(String title, Widget child, {Key? key}) => Card(
			key: key,
			child: Padding(
				padding: const EdgeInsets.all(16),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [Text(title, style: theme.textTheme.titleMedium), const SizedBox(height: 12), child],
				),
			),
		);

		Widget table(List<BarDatum> data) => ChartDataTable(
			title: l10n.progressShowTable,
			columns: (l10n.progressColumnDate, l10n.progressColumnCount),
			rows: [for (final d in data) (d.label, '${d.value}')],
		);

		return ListView(
			padding: const EdgeInsets.all(16),
			children: [
				Row(
					children: [
						_StatTile(label: l10n.progressLevel, value: '${summary.level.value}'),
						_StatTile(label: l10n.progressTotalExp, value: '${summary.totalExp}'),
						_StatTile(label: l10n.progressStreak, value: '${summary.currentStreak}'),
						_StatTile(label: l10n.progressLongestStreak, value: '${summary.longestStreak}'),
					],
				),
				const SizedBox(height: 16),
				section(
					l10n.progressMastery,
					key: const Key('progress.mastery'),
					mastery.total == 0
						? Text(l10n.progressMasteryEmpty)
						: SegmentedBar(
							segments: [
								Segment(label: l10n.masteryNew, value: mastery.newCount, color: ramp[0]),
								Segment(label: l10n.masteryLearning, value: mastery.learningCount, color: ramp[1]),
								Segment(label: l10n.masteryYoung, value: mastery.youngCount, color: ramp[2]),
								Segment(label: l10n.masteryMature, value: mastery.matureCount, color: ramp[3]),
							],
							legendText: (segment, percent) => l10n.progressLegendItem(segment.label, segment.value, percent),
						),
				),
				Padding(
					padding: const EdgeInsets.only(top: 8, bottom: 8),
					child: Align(
						alignment: Alignment.centerRight,
						child: Semantics(
							label: l10n.progressRange,
							child: SegmentedButton<ChartRange>(
								key: const Key('progress.range'),
								showSelectedIcon: false,
								segments: [
									ButtonSegment(value: ChartRange.week, label: Text(l10n.progressRangeWeek, key: const Key('progress.range.week'))),
									ButtonSegment(value: ChartRange.month, label: Text(l10n.progressRangeMonth, key: const Key('progress.range.month'))),
								],
								selected: {state.range},
								onSelectionChanged: (selection) => context.read<ProgressCubit>().selectRange(selection.single),
							),
						),
					),
				),
				section(
					l10n.progressForecast(state.range.days),
					key: const Key('progress.forecast'),
					Column(children: [SimpleBarChart(data: forecast, maxLabel: l10n.progressChartMax), table(forecast)]),
				),
				section(
					l10n.progressHistory(state.range.days),
					key: const Key('progress.history'),
					Column(children: [SimpleBarChart(data: history, maxLabel: l10n.progressChartMax), table(history)]),
				),
			],
		);
	}
}

/// Hero number with its label (a stat tile, not a chart).
class _StatTile extends StatelessWidget {
	const _StatTile({required this.label, required this.value});

	final String label;
	final String value;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		return Expanded(
			child: Column(
				children: [
					Text(value, style: theme.textTheme.headlineSmall),
					Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
				],
			),
		);
	}
}
