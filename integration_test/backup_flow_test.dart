import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/application/backup/backup_service.dart';
import 'package:word_monster/application/import/import_deck_service.dart';
import 'package:word_monster/application/learner/learner_service.dart';
import 'package:word_monster/infrastructure/persistence/encrypted_database.dart';
import 'package:word_monster/infrastructure/security/database_key_provider.dart';

/// Backup round trip at real scale (GRE: 7,511 cards with audio) on the
/// real platform: encrypted database, real file system.
///
/// Run: flutter test integration_test/backup_flow_test.dart -d linux --dart-define=APKG_PATH=/abs/GRE.apkg
const String apkgPath = String.fromEnvironment('APKG_PATH');

void main() {
	IntegrationTestWidgetsFlutterBinding.ensureInitialized();

	testWidgets('export and restore a full GRE library', (tester) async {
		final workDir = await Directory.systemTemp.createTemp('word_monster_it_backup_');
		addTearDown(() => workDir.delete(recursive: true));
		final key = await DatabaseKeyProvider(const FlutterSecureSecretStore()).obtainKey();
		final backupFile = '${workDir.path}/gre.wmbackup';

		// Device A: import GRE, export
		final deviceA = Directory('${workDir.path}/a')..createSync();
		await configureDependencies(
			executor: EncryptedDatabase.openFile(File('${deviceA.path}/db'), key),
			appDataPath: deviceA.path,
			tempPath: deviceA.path,
		);
		final import = locator<ImportDeckService>();
		final preview = await import.previewApkg(apkgPath);
		await import.importApkg(ImportApkgCommand(filePath: apkgPath, mapping: preview.suggestedMapping!));
		var stopwatch = Stopwatch()..start();
		final exported = await locator<BackupService>().export(backupFile);
		// ignore: avoid_print
		print('EXPORT_MS:${stopwatch.elapsedMilliseconds} cards=${exported.cards} media=${exported.mediaFiles} size=${File(backupFile).lengthSync() ~/ 1024 ~/ 1024}MB');
		await resetDependencies();

		// Device B: restore into an empty encrypted database
		final deviceB = Directory('${workDir.path}/b')..createSync();
		await configureDependencies(
			executor: EncryptedDatabase.openFile(File('${deviceB.path}/db'), key),
			appDataPath: deviceB.path,
			tempPath: deviceB.path,
		);
		stopwatch = Stopwatch()..start();
		final (restored, _) = await locator<BackupService>().restore(backupFile, reminderText: const ReminderText(title: 't', body: 'b'));
		// ignore: avoid_print
		print('RESTORE_MS:${stopwatch.elapsedMilliseconds} cards=${restored.cards} media=${restored.mediaFiles}');
		await resetDependencies();

		expect(restored.cards, exported.cards);
		expect(restored.mediaFiles, exported.mediaFiles);
		final restoredAudio = Directory('${deviceB.path}/media').listSync(recursive: true).whereType<File>().length;
		expect(restoredAudio, exported.mediaFiles);
	}, timeout: const Timeout(Duration(minutes: 5)));
}
