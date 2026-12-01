import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/presentation/backup/backup_file_gateway.dart';
import 'package:word_monster/presentation/import/apkg_file_picker.dart';

import '../application/battle/battle_service_test.dart' show FakeSpeciesRepository;
import '../helpers/card_fixtures.dart';
import '../helpers/fake_scheduling_algorithm.dart';
import '../helpers/monster_fixtures.dart';
import '../helpers/test_doubles.dart';

final DateTime harnessNow = DateTime(2026, 12, 1, 10);

/// Picker that returns a preset path.
final class FakeFilePicker implements ApkgFilePicker {
	String? path;

	@override
	Future<String?> pickApkg() async => path;
}

/// Writes backups to / reads them from preset paths.
final class FakeBackupFileGateway implements BackupFileGateway {
	String? exportPath;
	String? restorePath;
	final List<String> delivered = <String>[];

	@override
	Future<String?> chooseExportPath(String suggestedName) async => exportPath;

	@override
	Future<void> deliver(String path) async => delivered.add(path);

	@override
	Future<String?> pickBackupFile() async => restorePath;
}

/// Production composition root with an in-memory database, fixed clock and
/// deterministic scheduling.
Future<Directory> setUpApp({
	FakeFilePicker? picker,
	FakePronunciationPlayer? pronunciation,
	FakeReminderScheduler? reminders,
	FakeBackupFileGateway? backupFiles,
}) async {
	final workDir = Directory.systemTemp.createTempSync('word_monster_ui_');
	await configureDependencies(
		executor: NativeDatabase.memory(),
		appDataPath: workDir.path,
		tempPath: workDir.path,
		clock: FixedClock(harnessNow),
		algorithm: FakeSchedulingAlgorithm(),
		species: FakeSpeciesRepository([testSpecies()]),
		filePicker: picker ?? FakeFilePicker(),
		pronunciation: pronunciation ?? FakePronunciationPlayer(),
		reminders: reminders ?? FakeReminderScheduler(),
		backupFiles: backupFiles ?? FakeBackupFileGateway(),
		// Reproducible battles (question order, options, enemy).
		random: Random(42),
	);
	addTearDown(() async {
		await resetDependencies();
		if (workDir.existsSync()) {
			workDir.deleteSync(recursive: true);
		}
	});
	return workDir;
}

/// Creates the fixture deck "deck-1" with the given cards.
Future<void> seedDeck(List<Card> cards, {String name = 'GRE'}) async {
	final db = locator<AppDatabase>();
	await DriftDeckRepository(db).save(Deck.createUserDeck(id: testDeckId, name: name));
	await DriftCardRepository(db).saveAll(cards);
}
