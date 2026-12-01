import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../../application/ports/backup_store.dart';
import '../../application/ports/infrastructure_exception.dart';
import '../../application/ports/media_store.dart';
import '../../domain/domain.dart';
import '../anki/apkg_archive_reader.dart' show SizeLimitedFileOutput;
import '../media/file_media_store.dart';
import '../persistence/app_database.dart';
import '../persistence/drift_card_repository.dart';
import '../persistence/drift_deck_repository.dart';
import '../persistence/drift_learner_progress_repository.dart';
import '../persistence/drift_learner_repository.dart';
import '../persistence/drift_monster_collection_repository.dart';
import '../persistence/drift_review_log_repository.dart';

/// Safety limits for restoring untrusted backup files.
final class BackupLimits {
	const BackupLimits({
		this.maxFileBytes = 4 * 1024 * 1024 * 1024,
		this.maxEntries = 300000,
		this.maxDataBytes = 512 * 1024 * 1024,
		this.maxMediaFileBytes = 32 * 1024 * 1024,
	});

	final int maxFileBytes;
	final int maxEntries;
	final int maxDataBytes;
	final int maxMediaFileBytes;
}

/// Zip backup (FR-14): `manifest.json`, `data.json` and `media/<deck>/<card>.<ext>`.
///
/// Restore treats the file as untrusted: entry names are allow-listed,
/// sizes are capped while decompressing, and every record is rebuilt through
/// the domain constructors, which enforce the same invariants as normal use.
/// The database is replaced in one transaction; the media folder is swapped
/// only after that transaction commits. Error messages name fields, never
/// learner content.
final class ZipBackupStore implements BackupStore {
	ZipBackupStore({
		required AppDatabase db,
		required FileMediaStore media,
		required String appDataPath,
		required Clock clock,
		this.limits = const BackupLimits(),
	})  : _db = db,
			_media = media,
			_appDataPath = appDataPath,
			_clock = clock;

	static const String format = 'wordmonster-backup';
	static const int formatVersion = 1;
	static const String _manifestEntry = 'manifest.json';
	static const String _dataEntry = 'data.json';
	/// `media/<deckId>/<cardId>.<ext>`: both the zip entry names and the
	/// cards' audio references (FileMediaStore layout) must match it.
	static final RegExp _mediaEntry = RegExp(
		r'^media/[A-Za-z0-9_-]{1,64}/[A-Za-z0-9_-]{1,64}\.'
		'(${AudioFormats.supportedExtensions.join('|')})'
		r'$',
	);

	final AppDatabase _db;
	final FileMediaStore _media;
	final String _appDataPath;
	final Clock _clock;
	final BackupLimits limits;

	String get _mediaRoot => p.join(_appDataPath, FileMediaStore.mediaFolder);

	// ---------------------------------------------------------------- export

	@override
	Future<BackupSummary> exportTo(String path) async {
		// One transaction = one consistent snapshot of all tables.
		final data = await _db.transaction(_dumpData);
		final createdAt = _clock.now();
		final encoder = ZipFileEncoder()..create(path);
		var mediaFiles = 0;
		try {
			encoder.addArchiveFile(ArchiveFile.string(_dataEntry, jsonEncode(data)));
			final root = Directory(_mediaRoot);
			if (root.existsSync()) {
				for (final file in root.listSync(recursive: true).whereType<File>()) {
					final name = p.posix.joinAll(p.split(p.relative(file.path, from: _appDataPath)));
					if (!_mediaEntry.hasMatch(name)) {
						continue;
					}
					// Sync reads: per-file async I/O is slow on desktop embedders.
					encoder.addArchiveFile(ArchiveFile.bytes(name, file.readAsBytesSync()));
					mediaFiles++;
				}
			}
			final summary = BackupSummary(
				createdAt: createdAt,
				decks: (data['decks']! as List<Object?>).length,
				cards: (data['cards']! as List<Object?>).length,
				reviewLogs: (data['reviewLogs']! as List<Object?>).length,
				mediaFiles: mediaFiles,
			);
			encoder.addArchiveFile(ArchiveFile.string(_manifestEntry, jsonEncode({
				'format': format,
				'formatVersion': formatVersion,
				'schemaVersion': _db.schemaVersion,
				'createdAt': _micros(createdAt),
				'counts': {'decks': summary.decks, 'cards': summary.cards, 'reviewLogs': summary.reviewLogs, 'mediaFiles': mediaFiles},
			})));
			encoder.closeSync();
			return summary;
		} catch (error) {
			encoder.closeSync();
			_deleteQuietly(File(path));
			if (error is FileSystemException && error.osError?.errorCode == 28) {
				throw const StorageFullException('No space left while writing the backup');
			}
			rethrow;
		}
	}

	Future<Map<String, Object?>> _dumpData() async {
		final learner = await (_db.select(_db.learners)).getSingleOrNull();
		final progress = await (_db.select(_db.learnerProgressTable)).getSingleOrNull();
		return {
			'decks': [
				for (final d in await _db.select(_db.decks).get())
					{'id': d.id, 'name': d.name, 'source': d.source.name, 'builtInVersion': d.builtInVersion},
			],
			'cards': [
				for (final c in await _db.select(_db.cards).get())
					{
						'id': c.id,
						'deckId': c.deckId,
						'headword': c.headword,
						'meaningZh': c.meaningZh,
						'partOfSpeech': c.partOfSpeech,
						'phonetic': c.phonetic,
						'exampleSentence': c.exampleSentence,
						'audioRef': c.audioRef,
						'state': c.state.name,
						'learningStep': c.learningStep,
						'stability': c.stability,
						'difficulty': c.difficulty,
						'lastReviewedAt': _optionalMicros(c.lastReviewedAt),
						'dueAt': _optionalMicros(c.dueAt),
						'scheduledDays': c.scheduledDays,
						'reps': c.reps,
						'lapses': c.lapses,
					},
			],
			'reviewLogs': [
				for (final l in await _db.select(_db.reviewLogs).get())
					{
						'id': l.id,
						'cardId': l.cardId,
						'rating': l.rating.name,
						'source': l.source.name,
						'reviewedAt': _micros(l.reviewedAt),
						'stateBefore': l.stateBefore.name,
						'scheduledDays': l.scheduledDays,
						'affectsSchedule': l.affectsSchedule,
					},
			],
			'learner': learner == null
				? null
				: {
					'id': learner.id,
					'displayName': learner.displayName,
					'dailyNewLimit': learner.dailyNewLimit,
					'desiredRetention': learner.desiredRetention,
					'reminderHour': learner.reminderHour,
					'reminderMinute': learner.reminderMinute,
					'weakWindowSize': learner.weakWindowSize,
					'weakThreshold': learner.weakThreshold,
					'reminderEnabled': learner.reminderEnabled,
				},
			'progress': progress == null
				? null
				: {
					'totalExp': progress.totalExp,
					'streakCurrent': progress.streakCurrent,
					'streakLongest': progress.streakLongest,
					'streakLastDay': progress.streakLastDay,
				},
			'dailyActivities': [
				for (final a in await _db.select(_db.dailyActivities).get())
					{
						'day': a.day,
						'reviewCount': a.reviewCount,
						'newCardCount': a.newCardCount,
						'battleCount': a.battleCount,
						'correctCount': a.correctCount,
						'dailyQueueCompleted': a.dailyQueueCompleted,
					},
			],
			'ownedMonsters': [
				for (final m in await _db.select(_db.ownedMonsters).get())
					{'speciesId': m.speciesId, 'exp': m.exp, 'capturedAt': _micros(m.capturedAt)},
			],
		};
	}

	// --------------------------------------------------------------- restore

	@override
	Future<BackupSummary> restoreFrom(String path) async {
		final file = File(path);
		if (!file.existsSync()) {
			throw const InvalidBackupException('Backup file not found');
		}
		if (file.lengthSync() > limits.maxFileBytes) {
			throw const InvalidBackupException('Backup file is too large');
		}

		final input = InputFileStream(path);
		final staging = Directory('$_mediaRoot.restore');
		try {
			final archive = _decode(input);
			final manifest = _readJson(archive, _manifestEntry);
			_checkManifest(manifest);
			final backup = _parse(_readJson(archive, _dataEntry));

			if (staging.existsSync()) {
				staging.deleteSync(recursive: true);
			}
			var mediaFiles = 0;
			for (final entry in archive.files.where((e) => _mediaEntry.hasMatch(e.name))) {
				final target = File(p.join(staging.path, p.joinAll(entry.name.split('/').skip(1))));
				target.parent.createSync(recursive: true);
				_extract(entry, target.path, limits.maxMediaFileBytes);
				mediaFiles++;
			}

			await _db.transaction(() async {
				await _clearAll();
				await _write(backup);
			});

			_swapMediaFolder(staging);
			return BackupSummary(
				createdAt: DateTime.fromMicrosecondsSinceEpoch(_int(manifest, 'createdAt'), isUtc: true).toLocal(),
				decks: backup.decks.length,
				cards: backup.cards.length,
				reviewLogs: backup.logs.length,
				mediaFiles: mediaFiles,
			);
		} catch (_) {
			if (staging.existsSync()) {
				staging.deleteSync(recursive: true);
			}
			rethrow;
		} finally {
			await input.close();
		}
	}

	Archive _decode(InputFileStream input) {
		final Archive archive;
		try {
			archive = ZipDecoder().decodeStream(input);
		} on Object {
			throw const InvalidBackupException('File is not a valid zip archive');
		}
		if (archive.files.length > limits.maxEntries) {
			throw const InvalidBackupException('Backup has too many entries');
		}
		for (final entry in archive.files) {
			final known = entry.name == _manifestEntry || entry.name == _dataEntry || _mediaEntry.hasMatch(entry.name);
			if (!known || !entry.isFile || entry.isSymbolicLink) {
				throw const InvalidBackupException('Backup contains an unexpected entry');
			}
		}
		return archive;
	}

	Map<String, dynamic> _readJson(Archive archive, String name) {
		final entry = archive.find(name);
		if (entry == null) {
			throw InvalidBackupException('Backup is missing $name');
		}
		final temp = File(p.join(Directory.systemTemp.path, 'wm_backup_${_clock.now().microsecondsSinceEpoch}_$name'));
		try {
			_extract(entry, temp.path, limits.maxDataBytes);
			final decoded = jsonDecode(temp.readAsStringSync());
			if (decoded is! Map<String, dynamic>) {
				throw InvalidBackupException('$name is not a JSON object');
			}
			return decoded;
		} on FormatException {
			throw InvalidBackupException('$name is not valid JSON');
		} finally {
			_deleteQuietly(temp);
		}
	}

	void _checkManifest(Map<String, dynamic> manifest) {
		if (manifest['format'] != format) {
			throw const InvalidBackupException('Not a WordMonster backup');
		}
		final version = manifest['formatVersion'];
		final schema = manifest['schemaVersion'];
		if (version is! int || schema is! int) {
			throw const InvalidBackupException('Backup manifest is invalid');
		}
		if (version > formatVersion || schema > _db.schemaVersion) {
			throw const UnsupportedBackupVersionException('Backup was written by a newer app version');
		}
	}

	static void _extract(ArchiveFile entry, String path, int maxBytes) {
		if (entry.size > maxBytes) {
			throw const InvalidBackupException('Backup entry is too large');
		}
		final output = SizeLimitedFileOutput(path, maxBytes: maxBytes);
		try {
			entry.writeContent(output);
		} on InfrastructureException {
			throw const InvalidBackupException('Backup entry is too large');
		} on Object {
			throw const InvalidBackupException('Backup entry is corrupted');
		} finally {
			output.closeSync();
		}
	}

	/// Rebuilds every record through the domain, so invalid data is rejected
	/// before anything is written.
	_Backup _parse(Map<String, dynamic> data) {
		try {
			final today = StudyDay.of(_clock.now());
			final learner = data['learner'];
			final progress = data['progress'];
			return _Backup(
				decks: [
					for (final d in _list(data, 'decks'))
						Deck.restore(
							id: DeckId(_str(d, 'id')),
							name: _str(d, 'name'),
							source: DeckSource.values.byName(_str(d, 'source')),
							builtInVersion: _optStr(d, 'builtInVersion'),
						),
				],
				cards: [for (final c in _list(data, 'cards')) _card(c)],
				logs: [
					for (final l in _list(data, 'reviewLogs'))
						ReviewLog(
							id: LogId(_str(l, 'id')),
							cardId: CardId(_str(l, 'cardId')),
							rating: Rating.values.byName(_str(l, 'rating')),
							source: ReviewSource.values.byName(_str(l, 'source')),
							reviewedAt: _time(_int(l, 'reviewedAt')),
							stateBefore: CardState.values.byName(_str(l, 'stateBefore')),
							scheduledDays: _int(l, 'scheduledDays'),
							affectsSchedule: _bool(l, 'affectsSchedule'),
						),
				],
				learner: learner is Map<String, dynamic>
					? Learner(
						id: LearnerId(_str(learner, 'id')),
						displayName: _str(learner, 'displayName'),
						settings: StudySettings(
							dailyNewLimit: _int(learner, 'dailyNewLimit'),
							desiredRetention: _double(learner, 'desiredRetention'),
							reminderTime: ReminderTime(hour: _int(learner, 'reminderHour'), minute: _int(learner, 'reminderMinute')),
							weakWindowSize: _int(learner, 'weakWindowSize'),
							weakThreshold: _double(learner, 'weakThreshold'),
							reminderEnabled: _bool(learner, 'reminderEnabled'),
						),
					)
					: null,
				progress: progress is Map<String, dynamic>
					? (
						totalExp: _int(progress, 'totalExp'),
						streak: Streak(
							current: _int(progress, 'streakCurrent'),
							longest: _int(progress, 'streakLongest'),
							lastActiveDay: _optStr(progress, 'streakLastDay') == null ? null : StudyDay.parseIsoDate(_str(progress, 'streakLastDay')),
						),
					)
					: null,
				activities: [
					for (final a in _list(data, 'dailyActivities'))
						DailyActivity(
							day: StudyDay.parseIsoDate(_str(a, 'day')),
							reviewCount: _int(a, 'reviewCount'),
							newCardCount: _int(a, 'newCardCount'),
							battleCount: _int(a, 'battleCount'),
							correctCount: _int(a, 'correctCount'),
							dailyQueueCompleted: _bool(a, 'dailyQueueCompleted'),
						),
				],
				monsters: MonsterCollection([
					for (final m in _list(data, 'ownedMonsters'))
						OwnedMonster(speciesId: SpeciesId(_str(m, 'speciesId')), exp: _int(m, 'exp'), capturedAt: _time(_int(m, 'capturedAt'))),
				]),
				today: today,
			);
		} on InfrastructureException {
			rethrow;
		} on Object catch (error) {
			// ArgumentError / FormatException / domain exceptions: report the
			// kind of problem only, never the offending value.
			throw InvalidBackupException('Backup data is invalid (${error.runtimeType})');
		}
	}

	static Card _card(Map<String, dynamic> c) {
		final audio = _optStr(c, 'audioRef');
		if (audio != null && !_mediaEntry.hasMatch(audio)) {
			throw const InvalidBackupException('Backup contains an invalid audio reference');
		}
		final stability = c['stability'];
		return Card.restore(
			id: CardId(_str(c, 'id')),
			deckId: DeckId(_str(c, 'deckId')),
			content: WordContent(
				headword: _str(c, 'headword'),
				meaningZh: _str(c, 'meaningZh'),
				partOfSpeech: _optStr(c, 'partOfSpeech'),
				phonetic: _optStr(c, 'phonetic'),
				exampleSentence: _optStr(c, 'exampleSentence'),
				audioRef: audio == null ? null : AudioRef(audio),
			),
			state: CardState.values.byName(_str(c, 'state')),
			memory: stability == null
				? null
				: MemoryState(stability: _double(c, 'stability'), difficulty: _double(c, 'difficulty'), lastReviewedAt: _time(_int(c, 'lastReviewedAt'))),
			dueAt: c['dueAt'] == null ? null : _time(_int(c, 'dueAt')),
			learningStep: c['learningStep'] == null ? null : _int(c, 'learningStep'),
			scheduledDays: _int(c, 'scheduledDays'),
			reps: _int(c, 'reps'),
			lapses: _int(c, 'lapses'),
		);
	}

	Future<void> _clearAll() async {
		// Deleting decks cascades to cards and review logs.
		await _db.delete(_db.decks).go();
		await _db.delete(_db.learners).go();
		await _db.delete(_db.ownedMonsters).go();
		await _db.delete(_db.learnerProgressTable).go();
		await _db.delete(_db.dailyActivities).go();
	}

	Future<void> _write(_Backup backup) async {
		final decks = DriftDeckRepository(_db);
		for (final deck in backup.decks) {
			await decks.save(deck);
		}
		final cards = DriftCardRepository(_db);
		for (var i = 0; i < backup.cards.length; i += 500) {
			await cards.saveAll(backup.cards.skip(i).take(500).toList());
		}
		final logs = DriftReviewLogRepository(_db);
		for (var i = 0; i < backup.logs.length; i += 2000) {
			await logs.appendAll(backup.logs.skip(i).take(2000).toList());
		}
		if (backup.learner != null) {
			await DriftLearnerRepository(_db).save(backup.learner!);
		}
		await DriftMonsterCollectionRepository(_db).save(backup.monsters);

		final progress = backup.progress;
		final progressRepository = DriftLearnerProgressRepository(_db);
		if (progress != null) {
			final activities = backup.activities.isEmpty ? [DailyActivity(day: backup.today)] : backup.activities;
			for (final activity in activities) {
				await progressRepository.save(LearnerProgress(totalExp: progress.totalExp, streak: progress.streak, activity: activity));
			}
		}
	}

	void _swapMediaFolder(Directory staging) {
		final current = Directory(_mediaRoot);
		final old = Directory('$_mediaRoot.old');
		if (old.existsSync()) {
			old.deleteSync(recursive: true);
		}
		if (current.existsSync()) {
			current.renameSync(old.path);
		}
		if (staging.existsSync()) {
			staging.renameSync(current.path);
		}
		if (old.existsSync()) {
			old.deleteSync(recursive: true);
		}
		_media.invalidateDirectoryCache();
	}

	// --------------------------------------------------------------- helpers

	static int _micros(DateTime value) => const UtcMicrosConverter().toSql(value);

	static int? _optionalMicros(DateTime? value) => value == null ? null : _micros(value);

	static DateTime _time(int micros) => const UtcMicrosConverter().fromSql(micros);

	static List<Map<String, dynamic>> _list(Map<String, dynamic> data, String field) {
		final value = data[field];
		if (value is! List<dynamic>) {
			throw FormatException('missing list $field');
		}
		return [for (final item in value) item is Map<String, dynamic> ? item : throw FormatException('invalid item in $field')];
	}

	static String _str(Map<String, dynamic> m, String field) =>
		m[field] is String ? m[field] as String : throw FormatException('missing $field');

	static String? _optStr(Map<String, dynamic> m, String field) =>
		m[field] == null ? null : _str(m, field);

	static int _int(Map<String, dynamic> m, String field) =>
		m[field] is int ? m[field] as int : throw FormatException('missing $field');

	static double _double(Map<String, dynamic> m, String field) =>
		m[field] is num ? (m[field] as num).toDouble() : throw FormatException('missing $field');

	static bool _bool(Map<String, dynamic> m, String field) =>
		m[field] is bool ? m[field] as bool : throw FormatException('missing $field');

	static void _deleteQuietly(File file) {
		try {
			if (file.existsSync()) {
				file.deleteSync();
			}
		} on FileSystemException {
			// Temp files are also cleaned by the OS.
		}
	}
}

final class _Backup {
	const _Backup({
		required this.decks,
		required this.cards,
		required this.logs,
		required this.learner,
		required this.progress,
		required this.activities,
		required this.monsters,
		required this.today,
	});

	final List<Deck> decks;
	final List<Card> cards;
	final List<ReviewLog> logs;
	final Learner? learner;
	final ({int totalExp, Streak streak})? progress;
	final List<DailyActivity> activities;
	final MonsterCollection monsters;
	final StudyDay today;
}
