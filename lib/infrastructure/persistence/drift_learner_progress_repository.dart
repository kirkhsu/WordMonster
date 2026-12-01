import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import 'app_database.dart';

/// Drift implementation of [LearnerProgressRepository].
final class DriftLearnerProgressRepository implements LearnerProgressRepository {
	DriftLearnerProgressRepository(this._db);

	/// Single-learner app (E-01): progress belongs to the default learner.
	static final String _learnerId = Learner.defaultId.value;

	final AppDatabase _db;

	@override
	Future<LearnerProgress> load(StudyDay day) async {
		final totals = await (_db.select(_db.learnerProgressTable)..where((t) => t.id.equals(_learnerId)))
			.getSingleOrNull();
		final activityRow = await (_db.select(_db.dailyActivities)..where((t) => t.day.equals(day.toIsoDate())))
			.getSingleOrNull();

		final activity = activityRow == null
			? DailyActivity(day: day)
			: DailyActivity(
				day: day,
				reviewCount: activityRow.reviewCount,
				newCardCount: activityRow.newCardCount,
				battleCount: activityRow.battleCount,
				correctCount: activityRow.correctCount,
				dailyQueueCompleted: activityRow.dailyQueueCompleted,
			);
		if (totals == null) {
			return LearnerProgress(totalExp: 0, streak: Streak.none(), activity: activity);
		}
		// Domain constructors re-validate, so corrupted rows surface as errors.
		return LearnerProgress(
			totalExp: totals.totalExp,
			streak: Streak(
				current: totals.streakCurrent,
				longest: totals.streakLongest,
				lastActiveDay: totals.streakLastDay == null ? null : StudyDay.parseIsoDate(totals.streakLastDay!),
			),
			activity: activity,
		);
	}

	@override
	Future<void> save(LearnerProgress progress) async {
		final streak = progress.streak;
		final activity = progress.activity;
		await _db.into(_db.learnerProgressTable).insertOnConflictUpdate(
			LearnerProgressTableCompanion(
				id: Value(_learnerId),
				totalExp: Value(progress.totalExp),
				streakCurrent: Value(streak.current),
				streakLongest: Value(streak.longest),
				streakLastDay: Value(streak.lastActiveDay?.toIsoDate()),
			),
		);
		await _db.into(_db.dailyActivities).insertOnConflictUpdate(
			DailyActivitiesCompanion(
				day: Value(activity.day.toIsoDate()),
				reviewCount: Value(activity.reviewCount),
				newCardCount: Value(activity.newCardCount),
				battleCount: Value(activity.battleCount),
				correctCount: Value(activity.correctCount),
				dailyQueueCompleted: Value(activity.dailyQueueCompleted),
			),
		);
	}
}
