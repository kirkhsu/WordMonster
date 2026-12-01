import '../scheduling/scheduler.dart';
import '../shared/domain_exception.dart';

/// Local time of the daily review reminder (Flutter's TimeOfDay is not
/// available in the framework-free domain layer).
final class ReminderTime {
	ReminderTime({required this.hour, required this.minute}) {
		if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
			throw const InvalidStudySettingsException('reminder time must be within 00:00-23:59');
		}
	}

	final int hour;
	final int minute;

	@override
	bool operator ==(Object other) => other is ReminderTime && other.hour == hour && other.minute == minute;

	@override
	int get hashCode => Object.hash(hour, minute);
}

/// Learner preferences that drive queues and scheduling.
///
/// Throws [InvalidStudySettingsException] for out-of-range values, because
/// these come from user input on the settings screen.
final class StudySettings {
	StudySettings({
		required this.dailyNewLimit,
		required this.desiredRetention,
		required this.reminderTime,
		required this.weakWindowSize,
		required this.weakThreshold,
		this.reminderEnabled = false,
	}) {
		if (dailyNewLimit < 0 || dailyNewLimit > maxDailyNewLimit) {
			throw const InvalidStudySettingsException('dailyNewLimit must be within [0, $maxDailyNewLimit]');
		}
		if (!(desiredRetention >= Scheduler.minDesiredRetention &&
			desiredRetention <= Scheduler.maxDesiredRetention)) {
			throw const InvalidStudySettingsException(
				'desiredRetention must be within '
				'[${Scheduler.minDesiredRetention}, ${Scheduler.maxDesiredRetention}]',
			);
		}
		if (weakWindowSize < minWeakWindowSize || weakWindowSize > maxWeakWindowSize) {
			throw const InvalidStudySettingsException(
				'weakWindowSize must be within [$minWeakWindowSize, $maxWeakWindowSize]',
			);
		}
		if (!(weakThreshold > 0 && weakThreshold <= 1)) {
			throw const InvalidStudySettingsException('weakThreshold must be within (0, 1]');
		}
	}

	/// Defaults agreed in OOA 1.3. Reminders start disabled because they need
	/// the learner's notification permission (FR-13).
	factory StudySettings.defaults() => StudySettings(
		dailyNewLimit: 20,
		desiredRetention: 0.90,
		reminderTime: ReminderTime(hour: 20, minute: 0),
		weakWindowSize: 10,
		weakThreshold: 0.40,
	);

	static const int maxDailyNewLimit = 500;
	static const int minWeakWindowSize = 3;
	static const int maxWeakWindowSize = 50;

	final int dailyNewLimit;
	final double desiredRetention;
	final ReminderTime reminderTime;
	final int weakWindowSize;
	final double weakThreshold;

	/// Whether the daily review reminder is scheduled (FR-13).
	final bool reminderEnabled;

	/// Copy with some values replaced; the result is validated again.
	StudySettings copyWith({
		int? dailyNewLimit,
		double? desiredRetention,
		ReminderTime? reminderTime,
		int? weakWindowSize,
		double? weakThreshold,
		bool? reminderEnabled,
	}) =>
		StudySettings(
			dailyNewLimit: dailyNewLimit ?? this.dailyNewLimit,
			desiredRetention: desiredRetention ?? this.desiredRetention,
			reminderTime: reminderTime ?? this.reminderTime,
			weakWindowSize: weakWindowSize ?? this.weakWindowSize,
			weakThreshold: weakThreshold ?? this.weakThreshold,
			reminderEnabled: reminderEnabled ?? this.reminderEnabled,
		);
}
