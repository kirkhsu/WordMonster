import 'package:drift/drift.dart';

import '../../application/ports/stats_query.dart';
import '../../domain/domain.dart';
import 'app_database.dart';

/// SQL-aggregated statistics (CQRS-lite read side, NFR-02).
final class DriftStatsQuery implements StatsQuery {
	DriftStatsQuery(this._db);

	final AppDatabase _db;

	@override
	Future<MasteryDistribution> countByMastery(DeckId? deckId) async {
		// Same buckets as MasteryLevel.from, evaluated in SQL.
		final rows = await _db.customSelect(
			'SELECT CASE '
			"  WHEN state = 'newCard' THEN 'newCard' "
			"  WHEN state IN ('learning', 'relearning') THEN 'learning' "
			"  WHEN scheduled_days >= ?1 THEN 'mature' "
			"  ELSE 'young' END AS level, COUNT(*) AS n "
			'FROM cards WHERE (?2 IS NULL OR deck_id = ?2) GROUP BY level',
			variables: [const Variable<int>(MasteryLevel.matureIntervalDays), Variable<String>(deckId?.value)],
			readsFrom: {_db.cards},
		).get();
		final counts = {for (final row in rows) row.read<String>('level'): row.read<int>('n')};
		return MasteryDistribution(
			newCount: counts['newCard'] ?? 0,
			learningCount: counts['learning'] ?? 0,
			youngCount: counts['young'] ?? 0,
			matureCount: counts['mature'] ?? 0,
		);
	}

	@override
	Future<List<DueForecastEntry>> dueCountsByDay(StudyDay from, int days) async {
		if (days < 1) {
			throw ArgumentError.value(days, 'days', 'must be positive');
		}
		var last = from;
		for (var i = 1; i < days; i++) {
			last = last.next();
		}
		// Only due times are loaded (one integer per card); bucketing by
		// StudyDay in Dart keeps the 04:00 rollover and DST rules in one place.
		final cards = _db.cards;
		final query = _db.selectOnly(cards)
			..addColumns([cards.dueAt])
			..where(cards.state.equalsValue(CardState.newCard).not() &
				cards.dueAt.isSmallerThanValue(const UtcMicrosConverter().toSql(last.endsAt)));
		final counts = <StudyDay, int>{};
		for (final row in await query.get()) {
			final dueAt = cards.dueAt.converter.fromSql(row.read(cards.dueAt));
			if (dueAt == null) {
				continue;
			}
			final day = StudyDay.of(dueAt);
			final bucket = day.compareTo(from) < 0 ? from : day;
			counts.update(bucket, (n) => n + 1, ifAbsent: () => 1);
		}
		final forecast = <DueForecastEntry>[];
		var day = from;
		for (var i = 0; i < days; i++) {
			forecast.add(DueForecastEntry(day: day, dueCount: counts[day] ?? 0));
			day = day.next();
		}
		return forecast;
	}

	@override
	Future<List<DailyActivity>> activities(StudyDay from, StudyDay to) async {
		final table = _db.dailyActivities;
		final query = _db.select(table)
			..where((t) => t.day.isBetweenValues(from.toIsoDate(), to.toIsoDate()))
			..orderBy([(t) => OrderingTerm.asc(t.day)]);
		return [
			for (final row in await query.get())
				DailyActivity(
					day: StudyDay.parseIsoDate(row.day),
					reviewCount: row.reviewCount,
					newCardCount: row.newCardCount,
					battleCount: row.battleCount,
					correctCount: row.correctCount,
					dailyQueueCompleted: row.dailyQueueCompleted,
				),
		];
	}
}
