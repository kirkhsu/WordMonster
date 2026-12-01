import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_repository.dart';
import 'package:word_monster/infrastructure/persistence/encrypted_database.dart';

void main() {
	final key = 'a1' * 32;
	final wrongKey = 'b2' * 32;

	late Directory tempDir;
	late File file;

	setUp(() async {
		tempDir = await Directory.systemTemp.createTemp('word_monster_db_test_');
		file = File('${tempDir.path}/${EncryptedDatabase.fileName}');
	});

	tearDown(() => tempDir.delete(recursive: true));

	Future<void> writeLearner(String hexKey, String name) async {
		final db = AppDatabase(EncryptedDatabase.openFile(file, hexKey));
		await DriftLearnerRepository(db).save(Learner.createDefault()..rename(name));
		await db.close();
	}

	test('the bundled SQLite supports encryption (sqlite3mc)', () {
		// Arrange: sqlite3mc refuses keys on in-memory databases, so use a file.
		final raw = sqlite.sqlite3.open(file.path);
		addTearDown(raw.close);

		// Act & Assert
		expect(() => EncryptedDatabase.applyKey(raw, key), returnsNormally);
	});

	test('applyKey reports a wrong key as a SqliteException, not as missing encryption', () async {
		// Arrange
		await writeLearner(key, 'Secret');
		final raw = sqlite.sqlite3.open(file.path);
		addTearDown(raw.close);

		// Act & Assert
		expect(() => EncryptedDatabase.applyKey(raw, wrongKey), throwsA(isA<sqlite.SqliteException>()));
	});

	test('stores data encrypted and reads it back with the same key', () async {
		// Arrange
		await writeLearner(key, 'Encrypted');

		// Act
		final db = AppDatabase(EncryptedDatabase.openFile(file, key));
		final learner = await DriftLearnerRepository(db).load();
		await db.close();

		// Assert
		expect(learner.displayName, 'Encrypted');
		final header = latin1.decode((await file.readAsBytes()).take(15).toList());
		expect(header, isNot('SQLite format 3'));
	});

	test('cannot open the database with a wrong key', () async {
		// Arrange
		await writeLearner(key, 'Secret');

		// Act
		final db = AppDatabase(EncryptedDatabase.openFile(file, wrongKey));
		final attempt = DriftLearnerRepository(db).load();

		// Assert
		await expectLater(attempt, throwsA(anything));
		await db.close().catchError((Object _) {});
	});

	test('rejects a key that is not 64 lowercase hex characters', () {
		// Arrange & Act & Assert
		expect(() => EncryptedDatabase.openFile(file, "abc'; DROP TABLE x;--"), throwsArgumentError);
		expect(() => EncryptedDatabase.openFile(file, 'A1' * 32), throwsArgumentError);
	});
}
