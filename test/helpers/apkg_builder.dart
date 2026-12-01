import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// A note to put into a generated collection.
final class TestNote {
	const TestNote(this.id, this.noteType, this.fields);

	final int id;
	final String noteType;
	final List<String> fields;
}

/// Builds small legacy-format `.apkg` files (schema 11) for reader tests,
/// including deliberately malformed variants.
final class ApkgBuilder {
	ApkgBuilder(this.workDir);

	final Directory workDir;
	var _counter = 0;

	/// Raw SQLite bytes of the collection written by the last [build] call.
	List<int>? lastCollectionBytes;

	Future<File> build({
		Map<String, List<String>> noteTypes = const {
			'Basic': ['Front', 'Back', 'Audio'],
		},
		List<TestNote> notes = const [],
		String deckName = 'Test deck',
		Map<String, List<int>> media = const {},
		String collectionEntry = 'collection.anki2',
		Map<String, List<int>> extraEntries = const {},
		bool includeCollection = true,
		String? modelsJsonOverride,
	}) async {
		final id = _counter++;
		final entries = <String, List<int>>{};
		if (includeCollection) {
			entries[collectionEntry] = lastCollectionBytes = _collectionBytes(
				'${workDir.path}/collection_$id.sqlite',
				noteTypes,
				notes,
				deckName,
				modelsJsonOverride,
			);
		}
		final mediaIndex = <String, String>{};
		var mediaNumber = 0;
		media.forEach((fileName, bytes) {
			final entryName = '${mediaNumber++}';
			mediaIndex[entryName] = fileName;
			entries[entryName] = bytes;
		});
		entries['media'] = utf8.encode(jsonEncode(mediaIndex));
		entries.addAll(extraEntries);
		return zip(entries, name: 'deck_$id.apkg');
	}

	/// Writes an arbitrary zip file.
	Future<File> zip(Map<String, List<int>> entries, {String? name}) async {
		final archive = Archive();
		entries.forEach((entryName, bytes) => archive.addFile(ArchiveFile.bytes(entryName, bytes)));
		final file = File('${workDir.path}/${name ?? 'raw_${_counter++}.zip'}');
		await file.writeAsBytes(ZipEncoder().encodeBytes(archive));
		return file;
	}

	static List<int> _collectionBytes(
		String path,
		Map<String, List<String>> noteTypes,
		List<TestNote> notes,
		String deckName,
		String? modelsJsonOverride,
	) {
		final modelIds = <String, int>{};
		final models = <String, Object>{};
		var nextModelId = 1000;
		noteTypes.forEach((name, fields) {
			final modelId = nextModelId++;
			modelIds[name] = modelId;
			models['$modelId'] = {
				'name': name,
				'flds': [
					for (var i = 0; i < fields.length; i++) {'name': fields[i], 'ord': i},
				],
			};
		});
		final decks = {
			'1': {'name': 'Default'},
			'2': {'name': deckName},
		};

		final db = sqlite.sqlite3.open(path);
		try {
			db.execute('CREATE TABLE col (id INTEGER PRIMARY KEY, ver INTEGER, models TEXT, decks TEXT)');
			db.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, mid INTEGER, flds TEXT)');
			db.execute('CREATE TABLE cards (id INTEGER PRIMARY KEY, nid INTEGER, did INTEGER)');
			db.execute('INSERT INTO col VALUES (1, 11, ?, ?)', [modelsJsonOverride ?? jsonEncode(models), jsonEncode(decks)]);
			for (final note in notes) {
				db.execute('INSERT INTO notes VALUES (?, ?, ?)', [note.id, modelIds[note.noteType] ?? 9999, note.fields.join('\x1f')]);
				db.execute('INSERT INTO cards (nid, did) VALUES (?, 2)', [note.id]);
			}
		} finally {
			db.close();
		}
		return File(path).readAsBytesSync();
	}
}
