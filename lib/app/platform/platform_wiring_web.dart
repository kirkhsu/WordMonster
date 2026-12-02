import 'package:drift/drift.dart';

import '../../application/ports/anki_package_reader.dart';
import '../../application/ports/backup_store.dart';
import '../../application/ports/media_store.dart';
import '../../application/ports/pronunciation_player.dart';
import '../../application/ports/reminder_scheduler.dart';
import '../../domain/domain.dart';
import '../../infrastructure/audio/web_speech_backend.dart';
import '../../infrastructure/persistence/app_database.dart';
import '../../infrastructure/persistence/web_database.dart';
import '../../infrastructure/web/web_stubs.dart';

final class PlatformInitArgs {
	const PlatformInitArgs({required this.executor, required this.appDataPath, required this.tempPath});

	final QueryExecutor executor;
	final String appDataPath;
	final String tempPath;
}

Future<PlatformInitArgs> openDefaultPlatformInit() async => PlatformInitArgs(
	executor: WebDatabaseFactory.openDefault(),
	appDataPath: '/web',
	tempPath: '/web/tmp',
);

MediaStore createDefaultMediaStore(String appDataPath) => const WebMediaStore();

BackupStore createDefaultBackupStore({
	required AppDatabase db,
	required MediaStore media,
	required String appDataPath,
	required Clock clock,
}) => const WebBackupStore();

AnkiPackageReader createDefaultAnkiReader(String tempPath) => const WebAnkiPackageReader();

PronunciationPlayer createDefaultPronunciationPlayer({
	required MediaStore media,
	required String tempPath,
}) => const WebPronunciationPlayer();

ReminderScheduler createDefaultReminderScheduler() => const WebUnsupportedReminderScheduler();
