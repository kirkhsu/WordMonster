import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../security/database_key_provider.dart';

/// Opens the SQLite3MultipleCiphers-encrypted database (NFR-04).
///
/// Refuses to run when the loaded SQLite library cannot encrypt, so the app
/// never silently falls back to a plaintext database.
abstract final class EncryptedDatabase {
	static const String fileName = 'word_monster.db';

	/// Production executor: database in the app support directory, key from
	/// secure storage. Opened lazily on a background isolate.
	static QueryExecutor openDefault(DatabaseKeyProvider keyProvider) {
		return LazyDatabase(() async {
			final directory = await getApplicationSupportDirectory();
			final file = File(p.join(directory.path, fileName));
			return openFile(file, await keyProvider.obtainKey());
		});
	}

	/// Opens (or creates) an encrypted database at [file].
	static QueryExecutor openFile(File file, String hexKey) {
		if (!DatabaseKeyProvider.isValidKey(hexKey)) {
			throw ArgumentError('Database key must be 64 lowercase hex characters');
		}
		return NativeDatabase.createInBackground(
			file,
			setup: (database) => applyKey(database, hexKey),
		);
	}

	/// Must be the first statement on a new connection. Throws [StateError]
	/// when encryption is unavailable and [sqlite.SqliteException] when the
	/// key does not match an existing database.
	static void applyKey(sqlite.Database database, String hexKey) {
		if (!DatabaseKeyProvider.isValidKey(hexKey)) {
			throw ArgumentError('Database key must be 64 lowercase hex characters');
		}
		// The key must come first: sqlite3mc reads the (encrypted) schema on the
		// first statement. Plain SQLite silently ignores this pragma, which is
		// why encryption support is verified right after it.
		// Safe interpolation: hexKey is validated to [0-9a-f]{64}.
		database.execute("PRAGMA key = '$hexKey';");
		_ensureCipherAvailable(database);
		// Fails fast with "file is not a database" when the key is wrong.
		database.execute('SELECT count(*) FROM sqlite_master;');
	}

	static void _ensureCipherAvailable(sqlite.Database database) {
		try {
			database.select('SELECT sqlite3mc_version();');
		} on sqlite.SqliteException catch (error) {
			if (error.message.contains('no such function')) {
				throw StateError(
					'Loaded SQLite has no encryption support; '
					'check hooks.user_defines.sqlite3.source in pubspec.yaml',
				);
			}
			rethrow; // e.g. wrong key: "file is not a database"
		}
	}
}
