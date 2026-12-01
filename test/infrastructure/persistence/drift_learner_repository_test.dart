import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_unit_of_work.dart';

import '../../helpers/test_doubles.dart';

void main() {
	late AppDatabase db;
	late DriftLearnerRepository repository;

	setUp(() {
		db = newTestDatabase();
		repository = DriftLearnerRepository(db);
	});

	tearDown(() => db.close());

	test('load returns the default learner on first launch', () async {
		// Arrange & Act
		final learner = await repository.load();

		// Assert
		expect(learner.id, Learner.defaultId);
		expect(learner.settings.desiredRetention, 0.9);
	});

	test('save and load round-trip the settings', () async {
		// Arrange
		final learner = Learner.createDefault()
			..rename('Kirk')
			..updateSettings(StudySettings(
				dailyNewLimit: 5,
				desiredRetention: 0.85,
				reminderTime: ReminderTime(hour: 7, minute: 30),
				weakWindowSize: 8,
				weakThreshold: 0.5,
			));

		// Act
		await repository.save(learner);
		final loaded = await repository.load();

		// Assert
		expect(loaded.displayName, 'Kirk');
		expect(loaded.settings.dailyNewLimit, 5);
		expect(loaded.settings.desiredRetention, 0.85);
		expect(loaded.settings.reminderTime, ReminderTime(hour: 7, minute: 30));
		expect(loaded.settings.weakWindowSize, 8);
		expect(loaded.settings.weakThreshold, 0.5);
	});

	test('load rejects corrupted settings', () async {
		// Arrange
		await repository.save(Learner.createDefault());
		await db.customStatement('UPDATE learners SET desired_retention = 2.0');

		// Act & Assert
		expect(repository.load(), throwsA(isA<InvalidStudySettingsException>()));
	});

	test('DriftUnitOfWork rolls back every write when the action throws', () async {
		// Arrange
		final unitOfWork = DriftUnitOfWork(db);
		final learner = Learner.createDefault()..rename('Rolled back');

		// Act
		final attempt = unitOfWork.run(() async {
			await repository.save(learner);
			throw StateError('boom');
		});

		// Assert
		await expectLater(attempt, throwsStateError);
		expect((await repository.load()).displayName, 'Learner');
	});
}
