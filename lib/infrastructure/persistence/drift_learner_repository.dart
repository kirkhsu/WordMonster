import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import 'app_database.dart';

/// Drift implementation of [LearnerRepository].
final class DriftLearnerRepository implements LearnerRepository {
	DriftLearnerRepository(this._db);

	final AppDatabase _db;

	@override
	Future<Learner> load() async {
		final row = await (_db.select(_db.learners)
				..where((t) => t.id.equals(Learner.defaultId.value)))
			.getSingleOrNull();
		if (row == null) {
			return Learner.createDefault();
		}
		return Learner(
			id: LearnerId(row.id),
			displayName: row.displayName,
			// Re-validated: throws InvalidStudySettingsException on corrupt data.
			settings: StudySettings(
				dailyNewLimit: row.dailyNewLimit,
				desiredRetention: row.desiredRetention,
				reminderTime: ReminderTime(hour: row.reminderHour, minute: row.reminderMinute),
				weakWindowSize: row.weakWindowSize,
				weakThreshold: row.weakThreshold,
				reminderEnabled: row.reminderEnabled,
			),
		);
	}

	@override
	Future<void> save(Learner learner) async {
		final settings = learner.settings;
		await _db.into(_db.learners).insertOnConflictUpdate(
			LearnersCompanion(
				id: Value(learner.id.value),
				displayName: Value(learner.displayName),
				dailyNewLimit: Value(settings.dailyNewLimit),
				desiredRetention: Value(settings.desiredRetention),
				reminderHour: Value(settings.reminderTime.hour),
				reminderMinute: Value(settings.reminderTime.minute),
				weakWindowSize: Value(settings.weakWindowSize),
				weakThreshold: Value(settings.weakThreshold),
				reminderEnabled: Value(settings.reminderEnabled),
			),
		);
	}
}
