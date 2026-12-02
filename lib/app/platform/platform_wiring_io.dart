import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';

import '../../application/ports/anki_package_reader.dart';
import '../../application/ports/backup_store.dart';
import '../../application/ports/media_store.dart';
import '../../application/ports/pronunciation_player.dart';
import '../../application/ports/reminder_scheduler.dart';
import '../../domain/domain.dart';
import '../../infrastructure/anki/apkg_archive_reader.dart';
import '../../infrastructure/audio/linux_speech_backend.dart';
import '../../infrastructure/audio/pronunciation_player.dart';
import '../../infrastructure/backup/zip_backup_store.dart';
import '../../infrastructure/media/file_media_store.dart';
import '../../infrastructure/notification/local_notification_reminder_scheduler.dart';
import '../../infrastructure/persistence/app_database.dart';
import '../../infrastructure/persistence/encrypted_database.dart';
import '../../infrastructure/security/database_key_provider.dart';

final class PlatformInitArgs {
	const PlatformInitArgs({required this.executor, required this.appDataPath, required this.tempPath});

	final QueryExecutor executor;
	final String appDataPath;
	final String tempPath;
}

Future<PlatformInitArgs> openDefaultPlatformInit() async {
	final supportDir = await getApplicationSupportDirectory();
	final tempDir = await getTemporaryDirectory();
	return PlatformInitArgs(
		executor: EncryptedDatabase.openDefault(DatabaseKeyProvider(const FlutterSecureSecretStore())),
		appDataPath: supportDir.path,
		tempPath: tempDir.path,
	);
}

MediaStore createDefaultMediaStore(String appDataPath) => FileMediaStore(appDataPath);

BackupStore createDefaultBackupStore({
	required AppDatabase db,
	required MediaStore media,
	required String appDataPath,
	required Clock clock,
}) => ZipBackupStore(
	db: db,
	media: media as FileMediaStore,
	appDataPath: appDataPath,
	clock: clock,
);

AnkiPackageReader createDefaultAnkiReader(String tempPath) => ApkgArchiveReader(tempRootPath: tempPath);

PronunciationPlayer createDefaultPronunciationPlayer({
	required MediaStore media,
	required String tempPath,
}) {
	final audioBackend = AudioplayersBackend();
	final speechBackend = Platform.isLinux
		? LinuxSpeechBackend(audio: audioBackend, tempPath: tempPath)
		: FlutterTtsBackend();
	return AudioFirstPronunciationPlayer(media: media, audio: audioBackend, speech: speechBackend);
}

ReminderScheduler createDefaultReminderScheduler() => LocalNotificationReminderScheduler();
