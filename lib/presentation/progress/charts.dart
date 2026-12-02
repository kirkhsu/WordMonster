import 'package:material_ui/material_ui.dart';

/// Chart colors validated with the dataviz palette checker against the app's
/// Material 3 surfaces (light #fdf7ff, dark #141218). Do not change without
/// re-running the validator.
abstract final class ChartColors {
	/// Single-series bars (magnitude over time).
	static Color series(Brightness brightness) =>
		brightness == Brightness.dark ? const Color(0xFF519CED) : const Color(0xFF2370CD);

	/// Ordinal ramp for the four mastery stages, least to most mastered.
	/// Light: lightest step clears 2.29:1; dark: darkest step clears 2.65:1.
	static List<Color> masteryRamp(Brightness brightness) => brightness == Brightness.dark
		? const [Color(0xFF1757AC), Color(0xFF257DE0), Color(0xFF6AABF1), Color(0xFFB6D5F8)]
		: const [Color(0xFF6AABF1), Color(0xFF257DE0), Color(0xFF1757AC), Color(0xFF0E3D7E)];
}

/// One bar of a [SimpleBarChart].
final class BarDatum {
	const BarDatum({required this.label, required this.value, required this.tooltip});

	/// Short x-axis label (e.g. 12/03).
	final String label;
	final int value;

	/// Text shown on hover / long press and read by screen readers.
	final String tooltip;
}

/// Single-series vertical bar chart: thin bars anchored to a baseline with
/// 4px rounded data ends and a 2px gap, a recessive baseline, sparse x labels,
/// a max label instead of a grid, and a per-bar tooltip whose hit target is
/// the whole column (larger than the mark).
class SimpleBarChart extends StatelessWidget {
	const SimpleBarChart({super.key, required this.data, required this.maxLabel, this.height = 140});

	final List<BarDatum> data;
	final String Function(int max) maxLabel;
	final double height;

	static const double maxBarWidth = 24;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		final color = ChartColors.series(theme.brightness);
		final maxValue = data.fold<int>(0, (max, d) => d.value > max ? d.value : max);
		final labelStyle = theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

		return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
			children: [
				Text(maxLabel(maxValue), style: labelStyle),
				const SizedBox(height: 4),
				SizedBox(
					height: height,
					child: Row(
						crossAxisAlignment: CrossAxisAlignment.end,
						children: [
							for (final datum in data)
								Expanded(
									child: Tooltip(
										message: datum.tooltip,
										child: Semantics(
											label: datum.tooltip,
											child: Container(
												// Transparent column = generous hit target.
												color: Colors.transparent,
												alignment: Alignment.bottomCenter,
												padding: const EdgeInsets.symmetric(horizontal: 1),
												child: FractionallySizedBox(
													heightFactor: maxValue == 0 ? 0 : datum.value / maxValue,
													// Thin marks: at most 24px wide however wide the screen is.
													child: Center(
														child: Container(
															constraints: const BoxConstraints(maxWidth: maxBarWidth),
															decoration: BoxDecoration(
																color: color,
																borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
															),
														),
													),
												),
											),
										),
									),
								),
						],
					),
				),
				Divider(height: 1, thickness: 1, color: theme.colorScheme.outlineVariant),
				const SizedBox(height: 4),
				if (data.isNotEmpty) _axisLabels(labelStyle),
			],
		);
	}

	/// First, middle and last labels. Columns get narrow on a month of data
	/// (about 10px on a phone), so labels are positioned rather than placed in
	/// their columns: the first starts at the left edge, the last ends at the
	/// right edge, the middle one is centred under its bar.
	Widget _axisLabels(TextStyle? style) {
		Text label(int index) => Text(data[index].label, style: style, maxLines: 1, softWrap: false);
		final last = data.length - 1;
		final middle = data.length ~/ 2;
		return LayoutBuilder(
			// Full width so the right-aligned label sits at the chart's edge.
			builder: (context, constraints) => SizedBox(
				width: constraints.maxWidth,
				child: Stack(
					clipBehavior: Clip.none,
					children: [
						// Invisible text gives the row its height.
						Opacity(opacity: 0, child: Text('0', style: style)),
						Positioned(left: 0, top: 0, child: label(0)),
						if (middle != 0 && middle != last)
							Positioned(
								left: constraints.maxWidth * (middle + 0.5) / data.length,
								top: 0,
								child: FractionalTranslation(translation: const Offset(-0.5, 0), child: label(middle)),
							),
						if (last != 0) Positioned(right: 0, top: 0, child: label(last)),
					],
				),
			),
		);
	}
}

/// One segment of a [SegmentedBar].
final class Segment {
	const Segment({required this.label, required this.value, required this.color});

	final String label;
	final int value;
	final Color color;
}

/// Part-to-whole horizontal bar with a 2px surface gap between segments,
/// followed by a legend that always shows label, count and share, so identity
/// never depends on color alone.
class SegmentedBar extends StatelessWidget {
	const SegmentedBar({super.key, required this.segments, required this.legendText});

	final List<Segment> segments;
	final String Function(Segment segment, int percent) legendText;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		final total = segments.fold<int>(0, (sum, s) => sum + s.value);
		final visible = segments.where((s) => s.value > 0).toList();
		return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
			children: [
				ClipRRect(
					borderRadius: BorderRadius.circular(8),
					child: SizedBox(
						height: 22,
						child: Row(
							children: [
								for (var i = 0; i < visible.length; i++)
									Expanded(
										flex: visible[i].value,
										child: Tooltip(
											message: legendText(visible[i], _percent(visible[i].value, total)),
											child: Container(
												margin: EdgeInsets.only(left: i == 0 ? 0 : 2),
												color: visible[i].color,
											),
										),
									),
							],
						),
					),
				),
				const SizedBox(height: 14),
				for (final segment in segments)
					Padding(
						padding: const EdgeInsets.symmetric(vertical: 3),
						child: Row(
							children: [
								Container(
									width: 12,
									height: 12,
									decoration: BoxDecoration(color: segment.color, borderRadius: BorderRadius.circular(4)),
								),
								const SizedBox(width: 10),
								Text(legendText(segment, _percent(segment.value, total)), style: theme.textTheme.bodyMedium),
							],
						),
					),
			],
		);
	}

	static int _percent(int value, int total) => total == 0 ? 0 : (value * 100 / total).round();
}

/// Collapsible table with the exact numbers behind a chart (accessibility).
class ChartDataTable extends StatelessWidget {
	const ChartDataTable({super.key, required this.title, required this.columns, required this.rows});

	final String title;
	final (String, String) columns;
	final List<(String, String)> rows;

	@override
	Widget build(BuildContext context) {
		final theme = Theme.of(context);
		return ExpansionTile(
			shape: const Border(),
			collapsedShape: const Border(),
			title: Text(title, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
			tilePadding: EdgeInsets.zero,
			childrenPadding: const EdgeInsets.only(top: 4, bottom: 8),
			children: [
				Table(
					columnWidths: const {0: FlexColumnWidth(), 1: IntrinsicColumnWidth()},
					children: [
						TableRow(
							decoration: BoxDecoration(
								border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
							),
							children: [
								Padding(
									padding: const EdgeInsets.only(bottom: 6),
									child: Text(columns.$1, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
								),
								Padding(
									padding: const EdgeInsets.only(bottom: 6),
									child: Text(columns.$2, textAlign: TextAlign.end, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
								),
							],
						),
						for (final row in rows)
							TableRow(
								children: [
									Padding(
										padding: const EdgeInsets.symmetric(vertical: 5),
										child: Text(row.$1, style: theme.textTheme.bodyMedium),
									),
									Padding(
										padding: const EdgeInsets.symmetric(vertical: 5),
										child: Text(
											row.$2,
											textAlign: TextAlign.end,
											style: theme.textTheme.bodyMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
										),
									),
								],
							),
					],
				),
			],
		);
	}
}
