export 'backup_file_gateway_io.dart'
	if (dart.library.js_interop) 'backup_file_gateway_web.dart';

/// Where backups are written to and read from. Abstracted so widget tests
/// avoid platform dialogs.
abstract interface class BackupFileGateway {
	/// Path to write a new backup to, or null when cancelled.
	Future<String?> chooseExportPath(String suggestedName);

	/// Hands a written backup to the learner (share sheet on mobile).
	Future<void> deliver(String path);

	/// Backup file to restore, or null when cancelled.
	Future<String?> pickBackupFile();
}
