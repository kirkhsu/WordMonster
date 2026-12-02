import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../domain/domain.dart' show StudyDay;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/failure_view.dart';
import '../theme/app_theme.dart';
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
		final colors = AppColors.of(context);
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

		Widget section(String title, IconData icon, Widget child, {Key? key}) => Card(
			key: key,
			child: Padding(
				padding: const EdgeInsets.all(16),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						Row(
							children: [
								Icon(icon, size: 18, color: theme.colorScheme.primary),
								const SizedBox(width: 8),
								Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
							],
						),
						const SizedBox(height: 14),
						child,
					],
				),
			),
		);

		Widget table(List<BarDatum> data) => ChartDataTable(
			title: l10n.progressShowTable,
			columns: (l10n.progressColumnDate, l10n.progressColumnCount),
			rows: [for (final d in data) (d.label, '${d.value}')],
		);

		return ListView(
			padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
			children: [
				// 2x2 bento stat grid: crisp and uncrowded even at 360px phone width
				Row(
					children: [
						Expanded(
							child: _StatCard(
								label: l10n.progressLevel,
								value: '${summary.level.value}',
								icon: Icons.shield_rounded,
								tint: theme.colorScheme.primary,
								container: theme.colorScheme.primaryContainer,
							),
						),
						const SizedBox(width: 10),
						Expanded(
							child: _StatCard(
								label: l10n.progressTotalExp,
								value: '${summary.totalExp}',
								icon: Icons.bolt_rounded,
								tint: colors.info,
								container: colors.infoContainer,
							),
						),
					],
				),
				const SizedBox(height: 10),
				Row(
					children: [
						Expanded(
							child: _StatCard(
								label: l10n.progressStreak,
								value: '${summary.currentStreak}',
								icon: Icons.local_fire_department_rounded,
								tint: colors.streak,
								container: colors.streakContainer,
							),
						),
						const SizedBox(width: 10),
						Expanded(
							child: _StatCard(
								label: l10n.progressLongestStreak,
								value: '${summary.longestStreak}',
								icon: Icons.emoji_events_rounded,
								tint: colors.warning,
								container: colors.warningContainer,
							),
						),
					],
				),
				const SizedBox(height: 16),
				section(
					l10n.progressMastery,
					Icons.donut_large_rounded,
					key: const Key('progress.mastery'),
					mastery.total == 0
						? Text(l10n.progressMasteryEmpty, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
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
					padding: const EdgeInsets.only(top: 16, bottom: 10),
					child: Row(
						children: [
							Text(l10n.progressRange, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
							const Spacer(),
							Semantics(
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
						],
					),
				),
				section(
					l10n.progressForecast(state.range.days),
					Icons.event_available_rounded,
					key: const Key('progress.forecast'),
					Column(children: [SimpleBarChart(data: forecast, maxLabel: l10n.progressChartMax), table(forecast)]),
				),
				const SizedBox(height: 12),
				section(
					l10n.progressHistory(state.range.days),
					Icons.bar_chart_rounded,
					key: const Key('progress.history'),
					Column(children: [SimpleBarChart(data: history, maxLabel: l10n.progressChartMax), table(history)]),
				),
			],
		);
	}
}

/// Hero number with its label and icon badge (a stat tile, not a chart).
class _StatCard extends StatelessWidget {
	const _StatCard({
		required this.label,
		required this.value,
		required this.icon,
		required this.tint,
		required this.container,
	});

	final String label;
	final String value;
	final IconData icon;
	final Color tint;
	final Color container;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		return Card(
			child: Padding(
				padding: const EdgeInsets.all(14),
				child: Row(
					children: [
						Container(
							width: 40,
							height: 40,
							decoration: BoxDecoration(
								color: container,
								borderRadius: BorderRadius.circular(12),
							),
							child: Icon(icon, size: 20, color: tint),
						),
						const SizedBox(width: 12),
						Expanded(
							child: Column(
								crossAxisAlignment: CrossAxisAlignment.start,
								children: [
									Text(
										value,
										style: theme.textTheme.headlineSmall?.copyWith(
											fontFeatures: const [FontFeature.tabularFigures()],
										),
									),
									Text(
										label,
										maxLines: 1,
										overflow: TextOverflow.ellipsis,
										style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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
