import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:word_monster/presentation/progress/charts.dart';

void main() {
	testWidgets('a month of bars keeps its axis labels inside the chart at phone width', (tester) async {
		// Arrange: 360px phone minus list and card padding leaves 296px for 30 bars
		final data = [
			for (var i = 0; i < 30; i++) BarDatum(label: '11/${i + 1}', value: i, tooltip: 'day ${i + 1}'),
		];

		// Act
		await tester.pumpWidget(MaterialApp(
			home: Scaffold(
				body: Center(
					child: SizedBox(
						key: const Key('chart.box'),
						width: 296,
						child: SimpleBarChart(data: data, maxLabel: (max) => 'max $max'),
					),
				),
			),
		));

		// Assert: first label starts at the left edge, last ends at the right
		// edge, middle is centred under bar 15; none leaves the chart.
		final box = tester.getRect(find.byKey(const Key('chart.box')));
		final first = tester.getRect(find.text('11/1'));
		final middle = tester.getRect(find.text('11/16'));
		final last = tester.getRect(find.text('11/30'));
		expect(first.left, box.left);
		expect(last.right, moreOrLessEquals(box.right));
		expect(middle.center.dx, moreOrLessEquals(box.left + 296 * 15.5 / 30));
		for (final label in [first, middle, last]) {
			expect(label.left, greaterThanOrEqualTo(box.left));
			expect(label.right, lessThanOrEqualTo(box.right + 0.01));
		}
		expect(first.right, lessThan(middle.left));
		expect(middle.right, lessThan(last.left));
	});

	testWidgets('a single bar shows one label and no error', (tester) async {
		// Act
		await tester.pumpWidget(MaterialApp(
			home: Scaffold(
				body: SimpleBarChart(
					data: const [BarDatum(label: '12/1', value: 3, tooltip: '12/1')],
					maxLabel: (max) => 'max $max',
				),
			),
		));

		// Assert
		expect(find.text('12/1'), findsOneWidget);
		expect(tester.takeException(), isNull);
	});
}
