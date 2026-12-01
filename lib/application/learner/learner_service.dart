import '../../domain/domain.dart';
import '../ports/reminder_scheduler.dart';

/// Outcome of saving settings, for the settings screen.
enum SettingsUpdateResult {
	saved,

	/// Saved, but the reminder stays off: the learner refused permission.
	reminderPermissionDenied,

	/// Saved, but the reminder stays off: this platform cannot schedule it.
	reminderUnsupported,
}

/// Localized reminder notification texts.
final class ReminderText {
	const ReminderText({required this.title, required this.body});

	final String title;
	final String body;
}

/// Study settings and the daily reminder (OOA StudySettings, FR-13).
final class LearnerService {
	LearnerService({
		required LearnerRepository learner,
		required ReminderScheduler reminders,
		required UnitOfWork unitOfWork,
	})  : _learner = learner,
			_reminders = reminders,
			_unitOfWork = unitOfWork;

	final LearnerRepository _learner;
	final ReminderScheduler _reminders;
	final UnitOfWork _unitOfWork;

	bool get remindersSupported => _reminders.isSupported;

	Future<StudySettings> getSettings() async => (await _learner.load()).settings;

	/// Saves [settings] and (re)schedules or cancels the reminder. When the
	/// reminder cannot be enabled it is saved as disabled, so the stored
	/// setting always matches what the platform actually does.
	///
	/// Throws InvalidStudySettingsException for invalid values (validated by
	/// the [StudySettings] constructor before this call).
	Future<SettingsUpdateResult> updateSettings(StudySettings settings, {required ReminderText text}) async {
		var effective = settings;
		var result = SettingsUpdateResult.saved;
		if (settings.reminderEnabled) {
			if (!_reminders.isSupported) {
				effective = settings.copyWith(reminderEnabled: false);
				result = SettingsUpdateResult.reminderUnsupported;
			} else if (!await _reminders.requestPermission()) {
				effective = settings.copyWith(reminderEnabled: false);
				result = SettingsUpdateResult.reminderPermissionDenied;
			}
		}

		await _unitOfWork.run(() async {
			final learner = await _learner.load();
			learner.updateSettings(effective);
			await _learner.save(learner);
		});

		if (_reminders.isSupported) {
			if (effective.reminderEnabled) {
				await _reminders.scheduleDaily(effective.reminderTime, title: text.title, body: text.body);
			} else {
				await _reminders.cancel();
			}
		}
		return result;
	}
}
