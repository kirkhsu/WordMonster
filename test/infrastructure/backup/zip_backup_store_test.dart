import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/backup/backup_service.dart';
import 'package:word_monster/application/learner/learner_service.dart';
import 'package:word_monster/application/ports/infrastructure_exception.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/backup/zip_backup_store.dart';
import 'package:word_monster/infrastructure/media/file_media_store.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_progress_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_monster_collection_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_review_log_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_unit_of_work.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/monster_fixtures.dart';
import '../../helpers/test_doubles.dart';

/// One simulated device: its own database and media folder.
final class Device {
	Device(Directory root, String name)
		: path = '${root.path}/$name',
			db = newTestDatabase(seedDecks: false) {
		Directory(path).createSync();
		media = FileMediaStore(path);
		store = ZipBackupStore(db: db, media: media, appDataPath: path, clock: FixedClock(DateTime(2026, 12, 1, 21, 30)));
	}

	final String path;
	final AppDatabase db;
	late final FileMediaStore media;
	late final ZipBackupStore store;
}

void main() {
	late Directory root;
	late Device oldPhone;
	late Device newPhone;
	final today = StudyDay.of(DateTime(2026, 12, 1, 10));

	setUp(() async {
		root = await Directory.systemTemp.createTemp('word_monster_backup_');
		oldPhone = Device(root, 'old');
		newPhone = Device(root, 'new');
	});

	tearDown(() async {
		await oldPhone.db.close();
		await newPhone.db.close();
		await root.delete(recursive: true);
	});

	/// Fills the old phone with one of everything.
	Future<AudioRef> seed(Device device) async {
		await DriftDeckRepository(device.db).save(Deck.createImported(id: testDeckId, name: 'GRE'));
		final source = File('${root.path}/abandon.mp3')..writeAsBytesSync(List<int>.filled(300, 7));
		final audio = await device.media.saveAudio(deckId: testDeckId, cardId: const CardId('a'), sourcePath: source.path, originalFileName: 'abandon.mp3');
		await DriftCardRepository(device.db).saveAll([
			Card.createNew(id: const CardId('a'), deckId: testDeckId, content: WordContent(headword: 'abandon', meaningZh: '放棄', audioRef: audio)),
			Card.restore(
				id: const CardId('b'),
				deckId: testDeckId,
				content: WordContent(headword: 'abate', meaningZh: '減輕', phonetic: "[ə'beit]"),
				state: CardState.relearning,
				memory: MemoryState(stability: 2.5, difficulty: 6.25, lastReviewedAt: DateTime(2026, 11, 30, 8, 0, 0, 1, 2)),
				dueAt: DateTime(2026, 12, 1, 10, 10, 0, 3, 4),
				learningStep: 0,
				scheduledDays: 0,
				reps: 4,
				lapses: 1,
			),
		]);
		await DriftReviewLogRepository(device.db).append(testLog('b', Rating.again, DateTime(2026, 12, 1, 10, 0, 0, 5, 6)));
		await DriftLearnerRepository(device.db).save(Learner.createDefault()
			..rename('Kirk')
			..updateSettings(StudySettings.defaults().copyWith(dailyNewLimit: 7, reminderEnabled: true)));
		await DriftLearnerProgressRepository(device.db).save(LearnerProgress(
			totalExp: 345,
			streak: Streak(current: 3, longest: 9, lastActiveDay: today),
			activity: DailyActivity(day: today, reviewCount: 5, newCardCount: 2, battleCount: 1, correctCount: 4),
		));
		await DriftMonsterCollectionRepository(device.db).save(MonsterCollection()..collect(testSpecies(id: 'inkblot'), 0, DateTime(2026, 11, 20)));
		return audio;
	}

	test('export then restore on another device reproduces every record and the audio', () async {
		// Arrange
		final audio = await seed(oldPhone);
		final file = '${root.path}/backup.wmbackup';

		// Act
		final exported = await oldPhone.store.exportTo(file);
		final restored = await newPhone.store.restoreFrom(file);

		// Assert: counts
		expect([exported.decks, exported.cards, exported.reviewLogs, exported.mediaFiles], [1, 2, 1, 1]);
		expect([restored.decks, restored.cards, restored.reviewLogs, restored.mediaFiles], [1, 2, 1, 1]);
		expect(restored.createdAt, DateTime(2026, 12, 1, 21, 30));

		// Assert: data, including microsecond timestamps and learning state
		final db = newPhone.db;
		final b = (await DriftCardRepository(db).findById(const CardId('b')))!;
		expect(b.state, CardState.relearning);
		expect(b.learningStep, 0);
		expect(b.memory!.lastReviewedAt, DateTime(2026, 11, 30, 8, 0, 0, 1, 2));
		expect(b.dueAt, DateTime(2026, 12, 1, 10, 10, 0, 3, 4));
		expect(b.lapses, 1);
		final log = (await DriftReviewLogRepository(db).findRecentHistories(null, 10)).single.logs.single;
		expect(log.reviewedAt, DateTime(2026, 12, 1, 10, 0, 0, 5, 6));
		final learner = await DriftLearnerRepository(db).load();
		expect(learner.displayName, 'Kirk');
		expect(learner.settings.dailyNewLimit, 7);
		expect(learner.settings.reminderEnabled, isTrue);
		final progress = await DriftLearnerProgressRepository(db).load(today);
		expect(progress.totalExp, 345);
		expect(progress.streak.longest, 9);
		expect(progress.activity.reviewCount, 5);
		expect((await DriftMonsterCollectionRepository(db).load()).owns(const SpeciesId('inkblot')), isTrue);

		// Assert: audio file restored at the same relative path
		final a = (await DriftCardRepository(db).findById(const CardId('a')))!;
		expect(a.content.audioRef, audio);
		expect(File(newPhone.media.resolvePath(audio)).lengthSync(), 300);
	});

	test('restore replaces data that existed before', () async {
		// Arrange
		await seed(oldPhone);
		final file = '${root.path}/backup.wmbackup';
		await oldPhone.store.exportTo(file);
		await DriftDeckRepository(newPhone.db).save(Deck.createUserDeck(id: const DeckId('local'), name: 'local only'));
		await DriftCardRepository(newPhone.db).save(newTestCard(id: 'local-card', deckId: const DeckId('local')));

		// Act
		await newPhone.store.restoreFrom(file);

		// Assert
		expect(await DriftDeckRepository(newPhone.db).findById(const DeckId('local')), isNull);
		expect(await DriftCardRepository(newPhone.db).findById(const CardId('local-card')), isNull);
	});

	group('rejecting bad backups leaves current data untouched', () {
		late String file;

		setUp(() async {
			await DriftDeckRepository(newPhone.db).save(Deck.createUserDeck(id: const DeckId('keep'), name: 'keep me'));
			file = '${root.path}/bad.wmbackup';
		});

		Future<void> expectRejected(Matcher matcher) async {
			await expectLater(newPhone.store.restoreFrom(file), throwsA(matcher));
			expect(await DriftDeckRepository(newPhone.db).findById(const DeckId('keep')), isNotNull);
			expect(Directory('${newPhone.path}/media.restore').existsSync(), isFalse);
		}

		void writeZip(Map<String, String> entries) {
			final archive = Archive();
			entries.forEach((name, content) => archive.addFile(ArchiveFile.string(name, content)));
			File(file).writeAsBytesSync(ZipEncoder().encodeBytes(archive));
		}

		Future<Map<String, dynamic>> exportedData() async {
			await seed(oldPhone);
			await oldPhone.store.exportTo(file);
			final archive = ZipDecoder().decodeBytes(File(file).readAsBytesSync());
			return jsonDecode(utf8.decode(archive.find('data.json')!.content)) as Map<String, dynamic>;
		}

		String manifest({String format = ZipBackupStore.format, int formatVersion = 1, int schemaVersion = 2}) =>
			jsonEncode({'format': format, 'formatVersion': formatVersion, 'schemaVersion': schemaVersion, 'createdAt': 0});

		test('a file that is not a zip', () async {
			// Arrange
			File(file).writeAsStringSync('hello');

			// Act & Assert
			await expectRejected(isA<InvalidBackupException>());
		});

		test('a zip that is not a WordMonster backup', () async {
			// Arrange
			writeZip({'manifest.json': manifest(format: 'something-else'), 'data.json': '{}'});

			// Act & Assert
			await expectRejected(isA<InvalidBackupException>());
		});

		test('a backup from a newer app version', () async {
			// Arrange
			writeZip({'manifest.json': manifest(schemaVersion: 99), 'data.json': '{}'});

			// Act & Assert
			await expectRejected(isA<UnsupportedBackupVersionException>());
		});

		test('an unexpected entry name (path traversal)', () async {
			// Arrange
			writeZip({'manifest.json': manifest(), 'data.json': '{}', '../evil.sh': 'rm -rf /'});

			// Act & Assert
			await expectRejected(isA<InvalidBackupException>());
			expect(File('${root.path}/evil.sh').existsSync(), isFalse);
		});

		test('a record that breaks a domain invariant, without leaking its content', () async {
			// Arrange: a new card must not carry a schedule
			final data = await exportedData();
			(data['cards'] as List<dynamic>).first['dueAt'] = 123;
			writeZip({'manifest.json': manifest(), 'data.json': jsonEncode(data)});

			// Act & Assert
			await expectRejected(isA<InvalidBackupException>().having((e) => e.message, 'message', isNot(contains('abandon'))));
		});

		test('an audio reference pointing outside the media folder', () async {
			// Arrange
			final data = await exportedData();
			(data['cards'] as List<dynamic>).first['audioRef'] = '../../secret.db';
			writeZip({'manifest.json': manifest(), 'data.json': jsonEncode(data)});

			// Act & Assert
			await expectRejected(isA<InvalidBackupException>());
		});
	});

	test('BackupService re-applies the restored reminder on the new device', () async {
		// Arrange
		await seed(oldPhone);
		final file = '${root.path}/backup.wmbackup';
		await oldPhone.store.exportTo(file);
		final reminders = FakeReminderScheduler();
		final learner = LearnerService(learner: DriftLearnerRepository(newPhone.db), reminders: reminders, unitOfWork: DriftUnitOfWork(newPhone.db));
		final service = BackupService(store: newPhone.store, learner: learner);

		// Act
		final (summary, reminder) = await service.restore(file, reminderText: const ReminderText(title: 't', body: 'b'));

		// Assert
		expect(summary.cards, 2);
		expect(reminder, SettingsUpdateResult.saved);
		expect(reminders.scheduledAt, ReminderTime(hour: 20, minute: 0));
	});

	test('suggests a dated file name', () {
		// Arrange & Act & Assert
		expect(BackupService.suggestedFileName(DateTime(2026, 12, 1, 9, 5)), 'wordmonster-20261201-0905.wmbackup');
	});
}
