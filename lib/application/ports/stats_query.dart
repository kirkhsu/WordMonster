import '../../domain/domain.dart';

/// Card counts per MasteryLevel (FR-09); also gives deck completion.
final class MasteryDistribution {
	const MasteryDistribution({
		required this.newCount,
		required this.learningCount,
		required this.youngCount,
		required this.matureCount,
	});

	static const MasteryDistribution empty =
		MasteryDistribution(newCount: 0, learningCount: 0, youngCount: 0, matureCount: 0);

	final int newCount;
	final int learningCount;
	final int youngCount;
	final int matureCount;

	int get total => newCount + learningCount + youngCount + matureCount;

	/// Share of cards that have been studied at least once, in [0, 1].
	double get completion => total == 0 ? 0 : (total - newCount) / total;
}

/// Number of learned cards due on one study day (the first day also counts
/// overdue cards).
final class DueForecastEntry {
	const DueForecastEntry({required this.day, required this.dueCount});

	final StudyDay day;
	final int dueCount;
}

/// Read-side port: aggregates computed in SQL instead of loading thousands of
/// aggregates (CQRS-lite, NFR-02).
abstract interface class StatsQuery {
	Future<MasteryDistribution> countByMastery(DeckId? deckId);

	/// One entry per day for [days] days starting at [from].
	Future<List<DueForecastEntry>> dueCountsByDay(StudyDay from, int days);

	/// Stored activities between [from] and [to] (inclusive), oldest first;
	/// days without activity are omitted.
	Future<List<DailyActivity>> activities(StudyDay from, StudyDay to);
}
