import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/card_fixtures.dart';

/// Builds a history where ratings are ordered oldest first.
CardLogHistory historyOf(String cardId, List<Rating> ratingsOldestFirst) {
	final start = DateTime(2026, 11, 1, 10);
	final logs = <ReviewLog>[
		for (var i = 0; i < ratingsOldestFirst.length; i++)
			testLog(cardId, ratingsOldestFirst[i], start.add(Duration(days: i))),
	];
	return CardLogHistory(cardId: CardId(cardId), logs: logs);
}

void main() {
	const g = Rating.good;
	const x = Rating.again;

	group('WeakWordList.analyze', () {
		test('selects cards at or above the threshold, worst first', () {
			// Arrange
			final histories = [
				historyOf('half', [x, g, x, g]), // 50%
				historyOf('worst', [x, x, x, g]), // 75%
				historyOf('fine', [g, g, g, x]), // 25%
			];

			// Act
			final list = WeakWordList.analyze(histories, windowSize: 10, threshold: 0.4);

			// Assert
			expect(list.cardIds, [const CardId('worst'), const CardId('half')]);
		});

		test('includes a card whose error rate equals the threshold', () {
			// Arrange
			final histories = [historyOf('edge', [x, x, g, g, g])]; // 40%

			// Act
			final list = WeakWordList.analyze(histories, windowSize: 10, threshold: 0.4);

			// Assert
			expect(list.cardIds, [const CardId('edge')]);
		});

		test('ignores cards with fewer than the minimum number of logs', () {
			// Arrange
			final histories = [historyOf('few', [x, x])];

			// Act
			final list = WeakWordList.analyze(histories, windowSize: 10, threshold: 0.4);

			// Assert
			expect(list.isEmpty, isTrue);
		});

		test('only considers the most recent logs within the window', () {
			// Arrange: old mistakes fall outside the 3-log window
			final histories = [historyOf('recovered', [x, x, x, g, g, g])];

			// Act
			final list = WeakWordList.analyze(histories, windowSize: 3, threshold: 0.4);

			// Assert
			expect(list.isEmpty, isTrue);
		});

		test('rejects invalid window size and threshold', () {
			// Arrange
			WeakWordList smallWindow() => WeakWordList.analyze([], windowSize: 2, threshold: 0.4);
			WeakWordList zeroThreshold() => WeakWordList.analyze([], windowSize: 10, threshold: 0);
			WeakWordList bigThreshold() => WeakWordList.analyze([], windowSize: 10, threshold: 1.1);

			// Act & Assert
			expect(smallWindow, throwsArgumentError);
			expect(zeroThreshold, throwsArgumentError);
			expect(bigThreshold, throwsArgumentError);
		});
	});

	group('CardLogHistory', () {
		test('rejects logs that belong to another card', () {
			// Arrange
			final foreignLog = testLog('other', Rating.good, DateTime(2026, 11, 1));

			// Act
			CardLogHistory create() => CardLogHistory(cardId: const CardId('mine'), logs: [foreignLog]);

			// Assert
			expect(create, throwsArgumentError);
		});
	});
}
