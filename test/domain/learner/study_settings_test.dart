import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

StudySettings settingsWith({
	int dailyNewLimit = 20,
	double desiredRetention = 0.9,
	int weakWindowSize = 10,
	double weakThreshold = 0.4,
}) =>
	StudySettings(
		dailyNewLimit: dailyNewLimit,
		desiredRetention: desiredRetention,
		reminderTime: ReminderTime(hour: 20, minute: 0),
		weakWindowSize: weakWindowSize,
		weakThreshold: weakThreshold,
	);

void main() {
	group('StudySettings', () {
		test('defaults match OOA 1.3', () {
			// Arrange & Act
			final settings = StudySettings.defaults();

			// Assert
			expect(settings.dailyNewLimit, 20);
			expect(settings.desiredRetention, 0.90);
			expect(settings.weakWindowSize, 10);
			expect(settings.weakThreshold, 0.40);
		});

		test('accepts boundary values', () {
			// Arrange & Act
			final settings = settingsWith(dailyNewLimit: 0, desiredRetention: 0.97, weakWindowSize: 3, weakThreshold: 1);

			// Assert
			expect(settings.dailyNewLimit, 0);
		});

		test('rejects out-of-range values', () {
			// Arrange
			final invalid = <StudySettings Function()>[
				() => settingsWith(dailyNewLimit: -1),
				() => settingsWith(dailyNewLimit: StudySettings.maxDailyNewLimit + 1),
				() => settingsWith(desiredRetention: 0.5),
				() => settingsWith(desiredRetention: double.nan),
				() => settingsWith(weakWindowSize: 2),
				() => settingsWith(weakThreshold: 0),
			];

			// Act & Assert
			for (final create in invalid) {
				expect(create, throwsA(isA<InvalidStudySettingsException>()));
			}
		});

		test('rejects an invalid reminder time', () {
			// Arrange & Act & Assert
			expect(() => ReminderTime(hour: 24, minute: 0), throwsA(isA<InvalidStudySettingsException>()));
			expect(() => ReminderTime(hour: 8, minute: 60), throwsA(isA<InvalidStudySettingsException>()));
		});
	});

	group('Learner', () {
		test('createDefault uses the default id and settings', () {
			// Arrange & Act
			final learner = Learner.createDefault();

			// Assert
			expect(learner.id, Learner.defaultId);
			expect(learner.settings.dailyNewLimit, 20);
		});

		test('rename trims and rejects blank names', () {
			// Arrange
			final learner = Learner.createDefault();

			// Act
			learner.rename('  Kirk  ');

			// Assert
			expect(learner.displayName, 'Kirk');
			expect(() => learner.rename('   '), throwsArgumentError);
		});
	});
}
