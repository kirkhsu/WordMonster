import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../application/ports/anki_package_reader.dart';
import '../../application/ports/infrastructure_exception.dart';

/// Safety limits for untrusted packages (NFR-04, NFR-09). Real decks seen so
/// far: GRE 31 MB / 7.5k notes, "7000" 136 MB / 7.1k notes.
final class ApkgLimits {
	const ApkgLimits({
		this.maxPackageBytes = 2 * 1024 * 1024 * 1024,
		this.maxEntries = 100000,
		this.maxTotalUncompressedBytes = 4 * 1024 * 1024 * 1024,
		this.maxCollectionBytes = 512 * 1024 * 1024,
		this.maxMediaIndexBytes = 16 * 1024 * 1024,
		this.maxMediaFileBytes = 32 * 1024 * 1024,
	});

	final int maxPackageBytes;
	final int maxEntries;
	final int maxTotalUncompressedBytes;
	final int maxCollectionBytes;
	final int maxMediaIndexBytes;
	final int maxMediaFileBytes;
}

/// Reads legacy Anki packages (`collection.anki2` / `collection.anki21`,
/// schema 11 with JSON note types). The newer `collection.anki21b` format
/// (zstd + protobuf, Anki 2.1.50+) is rejected with a clear message.
///
/// Security measures:
/// - entry names are allow-listed and never used as output paths (zip slip);
/// - declared sizes are checked and decompression is byte-limited (zip bomb);
/// - the collection is opened read-only with `trusted_schema = OFF`;
/// - all metadata JSON is type-checked before use.
final class ApkgArchiveReader implements AnkiPackageReader {
	ApkgArchiveReader({required String tempRootPath, this.limits = const ApkgLimits()})
		: _tempRootPath = tempRootPath;

	static final Logger _log = Logger('ApkgArchiveReader');

	static const String _newFormatEntry = 'collection.anki21b';
	static const List<String> _collectionEntries = ['collection.anki21', 'collection.anki2'];
	static const String _mediaIndexEntry = 'media';
	static final RegExp _mediaEntryName = RegExp(r'^[0-9]{1,9}$');
	static const Set<String> _knownEntries = {'collection.anki2', 'collection.anki21', _newFormatEntry, _mediaIndexEntry, 'meta'};

	final String _tempRootPath;
	final ApkgLimits limits;

	@override
	Future<AnkiPackage> read(String filePath) async {
		final file = File(filePath);
		if (!await file.exists()) {
			throw const InvalidPackageException('Package file not found');
		}
		if (await file.length() > limits.maxPackageBytes) {
			throw PackageTooLargeException('Package exceeds ${limits.maxPackageBytes} bytes');
		}

		final input = InputFileStream(filePath);
		Directory? tempDir;
		try {
			final archive = _decode(input);
			_validateEntries(archive);
			if (archive.find(_newFormatEntry) != null) {
				throw const UnsupportedPackageVersionException(
					'This package uses the Anki 2.1.50+ format. '
					'Re-export it in Anki with "Support older Anki versions" enabled.',
				);
			}
			final collectionEntry = _collectionEntries.map(archive.find).whereType<ArchiveFile>().firstOrNull;
			if (collectionEntry == null) {
				throw const InvalidPackageException('Package has no Anki collection');
			}

			tempDir = await Directory(_tempRootPath).createTemp('apkg_');
			final collectionPath = p.join(tempDir.path, 'collection.sqlite');
			_extract(collectionEntry, collectionPath, limits.maxCollectionBytes);

			final mediaIndex = _readMediaIndex(archive, tempDir.path);
			final collection = _readCollection(collectionPath);
			return _ApkgPackage(
				input: input,
				archive: archive,
				tempDir: tempDir,
				mediaIndex: mediaIndex,
				maxMediaFileBytes: limits.maxMediaFileBytes,
				deckName: collection.deckName,
				noteTypes: collection.noteTypes,
				notes: collection.notes,
			);
		} catch (_) {
			await input.close();
			await _deleteQuietly(tempDir);
			rethrow;
		}
	}

	Archive _decode(InputFileStream input) {
		try {
			return ZipDecoder().decodeStream(input);
		} on Object {
			throw const InvalidPackageException('File is not a valid zip archive');
		}
	}

	void _validateEntries(Archive archive) {
		final files = archive.files;
		if (files.length > limits.maxEntries) {
			throw PackageTooLargeException('Package has more than ${limits.maxEntries} entries');
		}
		var total = 0;
		for (final entry in files) {
			final name = entry.name;
			if (!entry.isFile || entry.isSymbolicLink) {
				throw const InvalidPackageException('Package contains a directory or symbolic link');
			}
			if (!_knownEntries.contains(name) && !_mediaEntryName.hasMatch(name)) {
				// Legit packages only contain flat, well-known names; anything else
				// (e.g. "../x", "a/b") indicates a crafted archive.
				throw const InvalidPackageException('Package contains an unexpected entry name');
			}
			total += entry.size;
			if (total > limits.maxTotalUncompressedBytes) {
				throw PackageTooLargeException('Package expands to more than ${limits.maxTotalUncompressedBytes} bytes');
			}
		}
	}

	/// media index: {"0": "abandon.mp3", ...} -> {"abandon.mp3": "0"}.
	/// A missing or broken index only means "no media" (NFR-09).
	Map<String, String> _readMediaIndex(Archive archive, String tempDirPath) {
		final entry = archive.find(_mediaIndexEntry);
		if (entry == null || entry.size > limits.maxMediaIndexBytes) {
			return const {};
		}
		try {
			final path = p.join(tempDirPath, 'media.json');
			_extract(entry, path, limits.maxMediaIndexBytes);
			final decoded = jsonDecode(File(path).readAsStringSync());
			if (decoded is! Map<String, dynamic>) {
				return const {};
			}
			final index = <String, String>{};
			decoded.forEach((entryName, fileName) {
				if (fileName is String && _mediaEntryName.hasMatch(entryName) && archive.find(entryName) != null) {
					index[fileName] = entryName;
				}
			});
			return index;
		} on InfrastructureException catch (error) {
			_log.warning('Media index unreadable, importing without audio: ${error.runtimeType}');
			return const {};
		} on FormatException {
			_log.warning('Media index is not valid JSON, importing without audio');
			return const {};
		}
	}

	/// Decompresses [entry] to [path], aborting once [maxBytes] are exceeded
	/// even if the declared size lies.
	static void _extract(ArchiveFile entry, String path, int maxBytes) {
		if (entry.size > maxBytes) {
			throw PackageTooLargeException('Entry exceeds $maxBytes bytes');
		}
		final output = SizeLimitedFileOutput(path, maxBytes: maxBytes);
		try {
			entry.writeContent(output);
		} on InfrastructureException {
			rethrow;
		} on Object {
			throw const InvalidPackageException('Package entry is corrupted');
		} finally {
			output.closeSync();
		}
	}

	_Collection _readCollection(String path) {
		final db = sqlite.sqlite3.open(path, mode: sqlite.OpenMode.readOnly);
		try {
			// Do not run functions embedded in a crafted schema (views/triggers).
			db.execute('PRAGMA trusted_schema = OFF;');
			final col = db.select('SELECT models, decks FROM col LIMIT 1');
			if (col.isEmpty) {
				throw const InvalidPackageException('Anki collection metadata is missing');
			}
			final modelsJson = col.first['models'];
			if (modelsJson is! String || modelsJson.trim().isEmpty || modelsJson.trim() == '{}') {
				// Schema 18+ keeps note types in separate tables: not a legacy export.
				throw const UnsupportedPackageVersionException(
					'This collection uses a newer Anki schema. '
					'Re-export it in Anki with "Support older Anki versions" enabled.',
				);
			}
			final models = _parseModels(modelsJson);
			final deckNames = _parseDeckNames(col.first['decks']);

			final counts = <String, int>{};
			final notes = <AnkiNote>[];
			for (final row in db.select('SELECT id, mid, flds FROM notes ORDER BY id')) {
				final noteId = row['id'];
				final modelId = row['mid'];
				final fields = row['flds'];
				if (noteId is! int || modelId is! int || fields is! String) {
					continue;
				}
				final model = models[modelId.toString()] ?? const _Model(name: 'Unknown note type', fieldNames: []);
				counts.update(model.name, (count) => count + 1, ifAbsent: () => 1);
				notes.add(AnkiNote(
					noteId: noteId,
					noteTypeName: model.name,
					fieldNames: model.fieldNames,
					fieldValues: fields.split('\x1f'),
				));
			}

			final noteTypes = [
				for (final model in models.values)
					if ((counts[model.name] ?? 0) > 0)
						AnkiNoteType(name: model.name, fieldNames: model.fieldNames, noteCount: counts[model.name]!),
			]..sort((a, b) => b.noteCount.compareTo(a.noteCount));

			return _Collection(deckName: _mainDeckName(db, deckNames), noteTypes: noteTypes, notes: notes);
		} on sqlite.SqliteException {
			throw const InvalidPackageException('File is not a readable Anki collection');
		} on FormatException {
			throw const InvalidPackageException('Anki collection metadata is corrupted');
		} finally {
			db.close();
		}
	}

	static Map<String, _Model> _parseModels(String json) {
		final decoded = jsonDecode(json);
		if (decoded is! Map<String, dynamic>) {
			throw const FormatException('models is not an object');
		}
		final models = <String, _Model>{};
		decoded.forEach((id, value) {
			if (value is! Map<String, dynamic>) {
				return;
			}
			final name = value['name'];
			final fields = value['flds'];
			if (name is! String || fields is! List<dynamic>) {
				return;
			}
			final ordered = fields.whereType<Map<String, dynamic>>().toList()
				..sort((a, b) => ((a['ord'] as num?) ?? 0).compareTo((b['ord'] as num?) ?? 0));
			models[id] = _Model(
				name: name,
				fieldNames: [for (final field in ordered) field['name'] is String ? field['name'] as String : ''],
			);
		});
		return models;
	}

	static Map<String, String> _parseDeckNames(Object? json) {
		if (json is! String) {
			return const {};
		}
		final decoded = jsonDecode(json);
		if (decoded is! Map<String, dynamic>) {
			return const {};
		}
		return {
			for (final entry in decoded.entries)
				if (entry.value is Map<String, dynamic> && (entry.value as Map<String, dynamic>)['name'] is String)
					entry.key: (entry.value as Map<String, dynamic>)['name'] as String,
		};
	}

	/// The deck holding most cards; Anki's "::" hierarchy becomes " / ".
	static String _mainDeckName(sqlite.Database db, Map<String, String> deckNames) {
		final rows = db.select('SELECT did, COUNT(*) AS c FROM cards GROUP BY did ORDER BY c DESC LIMIT 1');
		final deckId = rows.isEmpty ? null : rows.first['did'];
		final name = deckNames[deckId?.toString()] ?? '';
		return name.split('::').map((part) => part.trim()).where((part) => part.isNotEmpty).join(' / ');
	}

	static Future<void> _deleteQuietly(Directory? directory) async {
		if (directory == null) {
			return;
		}
		try {
			await directory.delete(recursive: true);
		} on FileSystemException {
			// Temp files are also cleaned by the OS; nothing else to do.
		}
	}
}

/// Output stream that aborts once more than [maxBytes] have been written,
/// guarding against entries whose declared size is a lie (zip bomb).
final class SizeLimitedFileOutput extends OutputFileStream {
	SizeLimitedFileOutput(String path, {required this.maxBytes})
		: super.withFileHandle(FileHandle(path, mode: FileAccess.write));

	final int maxBytes;

	void _check() {
		if (length > maxBytes) {
			throw PackageTooLargeException('Entry expands to more than $maxBytes bytes');
		}
	}

	@override
	void writeByte(int value) {
		super.writeByte(value);
		_check();
	}

	@override
	void writeBytes(List<int> bytes, {int? length}) {
		super.writeBytes(bytes, length: length);
		_check();
	}

	@override
	void writeRange(Uint8List bytes, int start, int end) {
		super.writeRange(bytes, start, end);
		_check();
	}

	@override
	void writeStream(InputStream stream) {
		super.writeStream(stream);
		_check();
	}
}

final class _Model {
	const _Model({required this.name, required this.fieldNames});

	final String name;
	final List<String> fieldNames;
}

final class _Collection {
	const _Collection({required this.deckName, required this.noteTypes, required this.notes});

	final String deckName;
	final List<AnkiNoteType> noteTypes;
	final List<AnkiNote> notes;
}

final class _ApkgPackage implements AnkiPackage {
	_ApkgPackage({
		required InputFileStream input,
		required Archive archive,
		required Directory tempDir,
		required Map<String, String> mediaIndex,
		required int maxMediaFileBytes,
		required this.deckName,
		required this.noteTypes,
		required this.notes,
	})  : _input = input,
			_archive = archive,
			_tempDir = tempDir,
			_mediaIndex = mediaIndex,
			_maxMediaFileBytes = maxMediaFileBytes;

	final InputFileStream _input;
	final Archive _archive;
	final Directory _tempDir;
	final Map<String, String> _mediaIndex;
	final int _maxMediaFileBytes;
	bool _disposed = false;

	@override
	final String deckName;

	@override
	final List<AnkiNoteType> noteTypes;

	@override
	final List<AnkiNote> notes;

	@override
	Future<String?> extractMedia(String fileName) async {
		if (_disposed) {
			throw StateError('Package has been disposed');
		}
		final entryName = _mediaIndex[fileName];
		final entry = entryName == null ? null : _archive.find(entryName);
		if (entry == null || entry.size > _maxMediaFileBytes) {
			return null;
		}
		// Output name comes from the validated numeric entry name, never from fileName.
		final path = p.join(_tempDir.path, 'media_$entryName');
		try {
			ApkgArchiveReader._extract(entry, path, _maxMediaFileBytes);
			return path;
		} on InfrastructureException {
			return null;
		} finally {
			// Sync close: async file operations are slow on desktop embedders.
			entry.closeSync();
		}
	}

	@override
	Future<void> dispose() async {
		if (_disposed) {
			return;
		}
		_disposed = true;
		await _input.close();
		await ApkgArchiveReader._deleteQuietly(_tempDir);
	}
}
