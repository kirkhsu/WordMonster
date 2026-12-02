import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/ports/stats_query.dart';
import 'package:word_monster/application/progress/progress_query_service.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_progress_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_stats_query.dart';
import 'package:word_monster/presentation/progress/progress_cubit.dart';

import '../application/study/study_test_context.dart';

/// Real SQL statistics whose month-long forecast waits until [release].
final class _GatedStats implements StatsQuery {
	_GatedStats(this._inner);

	final StatsQuery _inner;
	final Completer<void> release = Completer<void>();

	@override
	Future<MasteryDistribution> countByMastery(DeckId? deckId) => _inner.countByMastery(deckId);

	@override
	Future<List<DueForecastEntry>> dueCountsByDay(StudyDay from, int days) async {
		if (days == ChartRange.month.days) {
			await release.future;
		}
		return _inner.dueCountsByDay(from, days);
	}

	@override
	Future<List<DailyActivity>> activities(StudyDay from, StudyDay to) => _inner.activities(from, to);
}

void main() {
	late StudyTestContext context;
	late _GatedStats stats;
	late ProgressCubit cubit;

	setUp(() {
		context = StudyTestContext(now: DateTime(2026, 12, 1, 10));
		stats = _GatedStats(DriftStatsQuery(context.db));
		final query = ProgressQueryService(progress: DriftLearnerProgressRepository(context.db), stats: stats, clock: context.clock);
		cubit = ProgressCubit(progress: query, clock: context.clock);
	});

	tearDown(() async {
		await cubit.close();
		await context.close();
	});

	test('charts show a week by default and a month on request (FR-10)', () async {
		// Arrange
		await cubit.load();
		final week = cubit.state as ProgressLoaded;

		// Act
		final switching = cubit.selectRange(ChartRange.month);
		stats.release.complete();
		await switching;

		// Assert
		final month = cubit.state as ProgressLoaded;
		expect(week.range, ChartRange.week);
		expect([week.forecast.length, week.history.length], [7, 7]);
		expect(month.range, ChartRange.month);
		expect([month.forecast.length, month.history.length], [30, 30]);
		expect(month.history.first.day, StudyDay.of(DateTime(2026, 11, 2, 10)));
		expect(month.history.last.day, StudyDay.of(DateTime(2026, 12, 1, 10)));
		expect(identical(month.summary, week.summary), isTrue, reason: 'only the charts are reloaded');
	});

	test('a superseded, slower range request never overwrites the latest choice', () async {
		// Arrange
		await cubit.load();

		// Act: month is still loading when the learner switches back to week
		final slowMonth = cubit.selectRange(ChartRange.month);
		await cubit.selectRange(ChartRange.week);
		stats.release.complete();
		await slowMonth;

		// Assert
		final state = cubit.state as ProgressLoaded;
		expect(state.range, ChartRange.week);
		expect(state.forecast.length, 7);
	});
}
