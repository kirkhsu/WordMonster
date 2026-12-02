import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:logging/logging.dart';
import 'package:sqlite3/wasm.dart';

/// Opens a persistent SQLite database in the browser / LG webOS TV Chromium
/// using `sqlite3.wasm` backed by IndexedDB (no Web Worker required, so it
/// also works from packaged webOS `file://` URLs).
abstract final class WebDatabaseFactory {
	static final Logger _log = Logger('WebDatabaseFactory');
	static const String _dbName = 'word_monster';
	static const String _dbPath = '/word_monster.db';
	static const String _wasmRelativeUrl = 'sqlite3.wasm';

	static QueryExecutor openDefault() {
		return LazyDatabase(() async {
			final sqlite3 = await WasmSqlite3.loadFromUrl(Uri.parse(_wasmRelativeUrl));
			try {
				final fs = await IndexedDbFileSystem.open(dbName: _dbName);
				sqlite3.registerVirtualFileSystem(fs, makeDefault: true);
				return WasmDatabase(sqlite3: sqlite3, path: _dbPath, fileSystem: fs);
			} on Object catch (error) {
				_log.warning('IndexedDB unavailable (${error.runtimeType}), falling back to in-memory database');
				sqlite3.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
				return WasmDatabase.inMemory(sqlite3);
			}
		});
	}
}
