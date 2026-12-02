import 'backup_file_gateway.dart';

/// Web / LG webOS fallback gateway: file-system backup dialogs are unavailable
/// on TV browsers, so export/restore gracefully cancels without crashing.
final class SystemBackupFileGateway implements BackupFileGateway {
	const SystemBackupFileGateway({required String tempPath});

	@override
	Future<String?> chooseExportPath(String suggestedName) async => null;

	@override
	Future<void> deliver(String path) async {}

	@override
	Future<String?> pickBackupFile() async => null;
}
