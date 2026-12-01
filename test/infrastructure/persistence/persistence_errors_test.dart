import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/ports/infrastructure_exception.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_review_log_repository.dart';
import 'package:word_monster/infrastructure/persistence/persistence_errors.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/test_doubles.dart';

/// Fills the database until SQLite reports SQLITE_FULL.
Future<void> fillCards(AppDatabase db) async {
	await DriftDeckRepository(db).save(Deck.createUserDeck(id: testDeckId, name: 'full'));
	final cards = DriftCardRepository(db);
	for (var batch = 0; batch < 200; batch++) {
		await cards.saveAll([
			for (var i = 0; i < 50; i++)
				Card.createNew(
					id: CardId('c-$batch-$i'),
					deckId: testDeckId,
					content: WordContent(headword: 'word$batch$i', meaningZh: '釋義' * 200),
				),
		]);
	}
}

void main() {
	group('translatePersistenceError', () {
		test('maps SQLITE_FULL to StorageFullException and other codes to PersistenceException', () {
			// Arrange
			final full = SqliteException(extendedResultCode: sqliteFull, message: 'database or disk is full');
			final constraint = SqliteException(extendedResultCode: 1555, message: 'UNIQUE constraint failed');

			// Act & Assert
			expect(translatePersistenceError(full, 'insert'), isA<StorageFullException>());
			expect(
				translatePersistenceError(constraint, 'insert'),
				isA<PersistenceException>().having((e) => e.message, 'message', 'SQLite error 1555 during insert'),
			);
		});

		test('leaves non-database errors untouched', () {
			// Arrange
			const domainError = DeckNotFoundException('x');
			final stateError = StateError('boom');

			// Act & Assert
			expect(translatePersistenceError(domainError, 'select'), same(domainError));
			expect(translatePersistenceError(stateError, 'select'), same(stateError));
		});

		test('never puts SQL arguments (learner content) into the message', () {
			// Arrange
			final error = SqliteException(
				extendedResultCode: 19,
				message: 'constraint failed',
				causingStatement: 'INSERT INTO cards VALUES (?)',
				parametersToStatement: ['secret-word'],
			);

			// Act
			final translated = translatePersistenceError(error, 'insert') as PersistenceException;

			// Assert
			expect(translated.toString(), isNot(contains('secret-word')));
			expect(translated.toString(), isNot(contains('INSERT')));
		});
	});

	group('PersistenceErrorInterceptor on a real database', () {
		test('a duplicate review log surfaces as PersistenceException', () async {
			// Arrange
			final db = newTestDatabase();
			addTearDown(db.close);
			await DriftCardRepository(db).save(newTestCard(id: 'a'));
			final logs = DriftReviewLogRepository(db);
			final log = testLog('a', Rating.good, DateTime(2026, 12, 1));
			await logs.append(log);

			// Act & Assert
			await expectLater(logs.append(log), throwsA(isA<PersistenceException>()));
		});

		test('a full database surfaces as StorageFullException (same isolate)', () async {
			// Arrange: cap the database at 64 pages
			final db = AppDatabase(NativeDatabase.memory(setup: (raw) => raw.execute('PRAGMA max_page_count = 64;')));
			addTearDown(db.close);

			// Act & Assert
			await expectLater(fillCards(db), throwsA(isA<StorageFullException>()));
		});

		test('a full database surfaces as StorageFullException from the background isolate', () async {
			// Arrange: production-style executor (DriftRemoteException wrapping)
			final dir = await Directory.systemTemp.createTemp('word_monster_full_');
			addTearDown(() => dir.delete(recursive: true));
			final db = AppDatabase(NativeDatabase.createInBackground(
				File('${dir.path}/full.db'),
				setup: (raw) => raw.execute('PRAGMA max_page_count = 64;'),
			));
			addTearDown(db.close);

			// Act & Assert
			await expectLater(fillCards(db), throwsA(isA<StorageFullException>()));
		});
	});
}
