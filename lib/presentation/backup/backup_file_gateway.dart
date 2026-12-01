import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../application/backup/backup_service.dart';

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

/// Desktop: system save dialog. Android / iOS have no save dialog in
/// `file_selector`, so the backup is written to the temp folder and offered
/// through the share sheet (save to Files, Drive, ...).
final class SystemBackupFileGateway implements BackupFileGateway {
	SystemBackupFileGateway({required String tempPath}) : _tempPath = tempPath;

	static const XTypeGroup _backups = XTypeGroup(
		label: 'WordMonster backup',
		extensions: [BackupService.fileExtension],
		mimeTypes: ['application/zip', 'application/octet-stream'],
		uniformTypeIdentifiers: ['public.data'],
	);

	final String _tempPath;

	bool get _isMobile => Platform.isAndroid || Platform.isIOS;

	@override
	Future<String?> chooseExportPath(String suggestedName) async {
		if (_isMobile) {
			return p.join(_tempPath, suggestedName);
		}
		final location = await getSaveLocation(suggestedName: suggestedName, acceptedTypeGroups: const [_backups]);
		return location?.path;
	}

	@override
	Future<void> deliver(String path) async {
		if (_isMobile) {
			await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
		}
	}

	@override
	Future<String?> pickBackupFile() async => (await openFile(acceptedTypeGroups: const [_backups]))?.path;
}
