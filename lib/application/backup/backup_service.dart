import '../learner/learner_service.dart';
import '../ports/backup_store.dart';

/// Backup and restore (FR-14), the only way to keep data across devices
/// since there is no cloud sync (Q6).
final class BackupService {
	BackupService({required BackupStore store, required LearnerService learner})
		: _store = store,
			_learner = learner;

	static const String fileExtension = 'wmbackup';

	final BackupStore _store;
	final LearnerService _learner;

	/// e.g. `wordmonster-20261201-2130.wmbackup`
	static String suggestedFileName(DateTime now) {
		String two(int n) => n.toString().padLeft(2, '0');
		return 'wordmonster-${now.year}${two(now.month)}${two(now.day)}-${two(now.hour)}${two(now.minute)}.$fileExtension';
	}

	Future<BackupSummary> export(String path) => _store.exportTo(path);

	/// Restores, then re-applies the restored reminder setting on this device:
	/// notification permission and schedules belong to the device, not to the
	/// backup.
	Future<(BackupSummary, SettingsUpdateResult)> restore(String path, {required ReminderText reminderText}) async {
		final summary = await _store.restoreFrom(path);
		final settings = await _learner.getSettings();
		final reminder = await _learner.updateSettings(settings, text: reminderText);
		return (summary, reminder);
	}
}
