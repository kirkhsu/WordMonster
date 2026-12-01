import '../shared/ids.dart';
import 'review_log.dart';

/// Recent review logs of one card, as returned by
/// ReviewLogRepository.findRecentHistories.
final class CardLogHistory {
	CardLogHistory({required this.cardId, required List<ReviewLog> logs})
		: logs = List<ReviewLog>.unmodifiable(logs) {
		for (final log in logs) {
			if (log.cardId != cardId) {
				throw ArgumentError('All logs must belong to card ${cardId.value}');
			}
		}
	}

	final CardId cardId;
	final List<ReviewLog> logs;
}

/// Cards with a high recent error rate (BR-05), worst first.
final class WeakWordList {
	const WeakWordList._(this.cardIds);

	/// A card needs at least this many logs in the window to be judged.
	static const int minLogs = 3;

	final List<CardId> cardIds;

	bool get isEmpty => cardIds.isEmpty;

	/// Selects cards whose error rate over their most recent [windowSize] logs
	/// is at least [threshold] (0 < threshold <= 1).
	static WeakWordList analyze(
		List<CardLogHistory> histories, {
		required int windowSize,
		required double threshold,
	}) {
		if (windowSize < minLogs) {
			throw ArgumentError.value(windowSize, 'windowSize', 'must be at least $minLogs');
		}
		if (!(threshold > 0 && threshold <= 1)) {
			throw ArgumentError.value(threshold, 'threshold', 'must be within (0, 1]');
		}

		final scored = <({CardId cardId, double errorRate})>[];
		for (final history in histories) {
			final recent = [...history.logs]
				..sort((a, b) => b.reviewedAt.compareTo(a.reviewedAt));
			final window = recent.take(windowSize).toList();
			if (window.length < minLogs) {
				continue;
			}
			final errors = window.where((log) => !log.isCorrect).length;
			final errorRate = errors / window.length;
			if (errorRate >= threshold) {
				scored.add((cardId: history.cardId, errorRate: errorRate));
			}
		}

		// List.sort is not stable; tie-break on id for deterministic order.
		scored.sort((a, b) {
			final byRate = b.errorRate.compareTo(a.errorRate);
			return byRate != 0 ? byRate : a.cardId.value.compareTo(b.cardId.value);
		});
		return WeakWordList._(List<CardId>.unmodifiable(scored.map((entry) => entry.cardId)));
	}
}
