import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:word_monster/application/deck/deck_service.dart';
import 'package:word_monster/application/learner/learner_service.dart';
import 'package:word_monster/application/ports/pronunciation_player.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/audio/pronunciation_player.dart';
import 'package:word_monster/infrastructure/media/file_media_store.dart';
import 'package:word_monster/infrastructure/notification/local_notification_reminder_scheduler.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_review_log_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_unit_of_work.dart';

import '../helpers/card_fixtures.dart';
import '../helpers/test_doubles.dart';

const ReminderText text = ReminderText(title: 'WordMonster', body: 'Time to review');

void main() {
	group('StudySettings', () {
		test('starts with reminders off and validates copies', () {
			// Arrange
			final defaults = StudySettings.defaults();

			// Act
			final changed = defaults.copyWith(reminderEnabled: true, dailyNewLimit: 5);

			// Assert
			expect(defaults.reminderEnabled, isFalse);
			expect(changed.reminderEnabled, isTrue);
			expect(changed.dailyNewLimit, 5);
			expect(changed.weakWindowSize, defaults.weakWindowSize);
			expect(() => defaults.copyWith(desiredRetention: 0.99), throwsA(isA<InvalidStudySettingsException>()));
		});
	});

	group('LearnerService (FR-13)', () {
		late AppDatabase db;
		late DriftLearnerRepository learner;

		setUp(() {
			db = newTestDatabase();
			learner = DriftLearnerRepository(db);
		});
		tearDown(() => db.close());

		LearnerService serviceWith(FakeReminderScheduler reminders) =>
			LearnerService(learner: learner, reminders: reminders, unitOfWork: DriftUnitOfWork(db));

		test('enabling the reminder with permission saves it and schedules it', () async {
			// Arrange
			final reminders = FakeReminderScheduler();
			final settings = StudySettings.defaults().copyWith(reminderEnabled: true, reminderTime: ReminderTime(hour: 7, minute: 30));

			// Act
			final result = await serviceWith(reminders).updateSettings(settings, text: text);

			// Assert
			expect(result, SettingsUpdateResult.saved);
			expect(reminders.scheduledAt, ReminderTime(hour: 7, minute: 30));
			expect(reminders.scheduledBody, 'Time to review');
			expect((await learner.load()).settings.reminderEnabled, isTrue);
		});

		test('a refused permission saves the reminder as disabled', () async {
			// Arrange
			final reminders = FakeReminderScheduler(grantPermission: false);

			// Act
			final result = await serviceWith(reminders).updateSettings(StudySettings.defaults().copyWith(reminderEnabled: true), text: text);

			// Assert
			expect(result, SettingsUpdateResult.reminderPermissionDenied);
			expect(reminders.scheduledAt, isNull);
			expect(reminders.cancelCount, 1);
			expect((await learner.load()).settings.reminderEnabled, isFalse);
		});

		test('an unsupported platform saves the reminder as disabled without touching the scheduler', () async {
			// Arrange
			final reminders = FakeReminderScheduler(isSupported: false);

			// Act
			final result = await serviceWith(reminders).updateSettings(StudySettings.defaults().copyWith(reminderEnabled: true, dailyNewLimit: 7), text: text);

			// Assert
			expect(result, SettingsUpdateResult.reminderUnsupported);
			expect(reminders.cancelCount, 0);
			final saved = (await learner.load()).settings;
			expect(saved.reminderEnabled, isFalse);
			expect(saved.dailyNewLimit, 7);
		});

		test('disabling the reminder cancels it', () async {
			// Arrange
			final reminders = FakeReminderScheduler();
			final service = serviceWith(reminders);
			await service.updateSettings(StudySettings.defaults().copyWith(reminderEnabled: true), text: text);

			// Act
			await service.updateSettings(StudySettings.defaults(), text: text);

			// Assert
			expect(reminders.scheduledAt, isNull);
			expect(reminders.cancelCount, 1);
		});
	});

	group('Card browsing and deletion (FR-01)', () {
		late Directory workDir;
		late AppDatabase db;
		late DriftCardRepository cards;
		late FileMediaStore media;
		late DeckService service;

		setUp(() async {
			workDir = await Directory.systemTemp.createTemp('word_monster_cards_');
			db = newTestDatabase();
			cards = DriftCardRepository(db);
			media = FileMediaStore(workDir.path);
			service = DeckService(decks: DriftDeckRepository(db), cards: cards, media: media, unitOfWork: DriftUnitOfWork(db), ids: SequentialIdGenerator());
		});
		tearDown(() async {
			await db.close();
			await workDir.delete(recursive: true);
		});

		test('lists a deck in creation order, page by page', () async {
			// Arrange
			await cards.saveAll([for (var i = 0; i < 5; i++) newTestCard(id: 'c$i', headword: 'w$i')]);

			// Act
			final first = await service.listCards(testDeckId, limit: 2);
			final second = await service.listCards(testDeckId, offset: 2, limit: 2);
			final last = await service.listCards(testDeckId, offset: 4, limit: 2);

			// Assert
			expect(first.map((c) => c.id.value), ['c0', 'c1']);
			expect(second.map((c) => c.id.value), ['c2', 'c3']);
			expect(last.map((c) => c.id.value), ['c4']);
		});

		test('searches headwords by case-insensitive prefix, treating % and _ literally', () async {
			// Arrange
			await cards.saveAll([
				newTestCard(id: 'a', headword: 'Abandon'),
				newTestCard(id: 'b', headword: 'abate'),
				newTestCard(id: 'c', headword: 'cab'),
				newTestCard(id: 'd', headword: '100%'),
				newTestCard(id: 'other', headword: 'abyss', deckId: const DeckId('deck-2')),
			]);

			// Act
			final ab = await service.listCards(testDeckId, query: ' AB');
			final percent = await service.listCards(testDeckId, query: '%');
			final underscore = await service.listCards(testDeckId, query: '_');

			// Assert
			expect(ab.map((c) => c.id.value), ['a', 'b']);
			expect(percent, isEmpty);
			expect(underscore, isEmpty);
		});

		test('deleting a card removes its review logs and audio file', () async {
			// Arrange
			final source = File('${workDir.path}/src.mp3')..writeAsBytesSync([1, 2, 3]);
			final audio = await media.saveAudio(deckId: testDeckId, cardId: const CardId('a'), sourcePath: source.path, originalFileName: 'a.mp3');
			await cards.save(Card.createNew(id: const CardId('a'), deckId: testDeckId, content: sampleContent().withAudioRef(audio)));
			await DriftReviewLogRepository(db).append(testLog('a', Rating.good, DateTime(2026, 12, 1)));

			// Act
			await service.deleteCard(const CardId('a'));

			// Assert
			expect(await cards.findById(const CardId('a')), isNull);
			expect(await DriftReviewLogRepository(db).findRecentHistories(null, 10), isEmpty);
			expect(File(media.resolvePath(audio)).existsSync(), isFalse);
		});

		test('refuses to delete a card of a built-in deck or an unknown card', () async {
			// Arrange
			await DriftDeckRepository(db).save(Deck.createBuiltIn(id: const DeckId('builtin'), name: 'TOEIC', version: '1'));
			await cards.save(newTestCard(id: 'b', deckId: const DeckId('builtin')));

			// Act & Assert
			await expectLater(service.deleteCard(const CardId('b')), throwsA(isA<DeckNotEditableException>()));
			await expectLater(service.deleteCard(const CardId('nope')), throwsA(isA<CardNotFoundException>()));
			expect(await cards.findById(const CardId('b')), isNotNull);
		});
	});

	group('AudioFirstPronunciationPlayer (FR-12)', () {
		late Directory workDir;
		late FileMediaStore media;
		late _FakeAudio audio;
		late _FakeSpeech speech;
		late AudioFirstPronunciationPlayer player;

		setUp(() async {
			workDir = await Directory.systemTemp.createTemp('word_monster_audio_');
			media = FileMediaStore(workDir.path);
			audio = _FakeAudio();
			speech = _FakeSpeech();
			player = AudioFirstPronunciationPlayer(media: media, audio: audio, speech: speech);
		});
		tearDown(() => workDir.delete(recursive: true));

		test('plays the imported recording when it exists', () async {
			// Arrange
			final source = File('${workDir.path}/src.mp3')..writeAsBytesSync([1]);
			final ref = await media.saveAudio(deckId: testDeckId, cardId: const CardId('a'), sourcePath: source.path, originalFileName: 'a.mp3');

			// Act
			final result = await player.pronounce(sampleContent().withAudioRef(ref));

			// Assert
			expect(result, PronunciationResult.playedAudio);
			expect(audio.played.single, media.resolvePath(ref));
			expect(speech.spoken, isEmpty);
		});

		test('falls back to speech without a recording, a missing file or a failing player', () async {
			// Arrange
			final missing = sampleContent(headword: 'gone').withAudioRef(const AudioRef('media/deck-1/gone.mp3'));
			final source = File('${workDir.path}/src.mp3')..writeAsBytesSync([1]);
			final ref = await media.saveAudio(deckId: testDeckId, cardId: const CardId('b'), sourcePath: source.path, originalFileName: 'b.mp3');
			audio.failNext = true;

			// Act
			final none = await player.pronounce(sampleContent(headword: 'typed'));
			final gone = await player.pronounce(missing);
			final broken = await player.pronounce(sampleContent(headword: 'broken').withAudioRef(ref));

			// Assert
			expect([none, gone, broken], everyElement(PronunciationResult.spokeText));
			expect(speech.spoken, ['typed', 'gone', 'broken']);
		});

		test('reports unavailable when there is no recording and no speech engine', () async {
			// Arrange
			speech.available = false;

			// Act
			final result = await player.pronounce(sampleContent());

			// Assert
			expect(result, PronunciationResult.unavailable);
		});

		test('reads only the English part of the example, never the recording', () async {
			// Arrange
			final source = File('${workDir.path}/src.mp3')..writeAsBytesSync([1]);
			final ref = await media.saveAudio(deckId: testDeckId, cardId: const CardId('a'), sourcePath: source.path, originalFileName: 'a.mp3');
			final content = WordContent(
				headword: 'abandon',
				meaningZh: '放棄',
				exampleSentence: 'Do not abandon yourself to drinking. 不要沉溺於飲酒。',
			).withAudioRef(ref);

			// Act
			final result = await player.speakExample(content);

			// Assert
			expect(result, PronunciationResult.spokeText);
			expect(speech.spoken, ['Do not abandon yourself to drinking.']);
			expect(audio.played, isEmpty);
		});

		test('example is unavailable without English text or a speech engine', () async {
			// Arrange
			final noEnglish = WordContent(headword: 'abandon', meaningZh: '放棄', exampleSentence: '他放棄了。');
			final english = WordContent(headword: 'abandon', meaningZh: '放棄', exampleSentence: 'They abandoned the ship.');

			// Act
			final withoutExample = await player.speakExample(sampleContent());
			final withoutEnglish = await player.speakExample(noEnglish);
			speech.available = false;
			final withoutEngine = await player.speakExample(english);

			// Assert
			expect([withoutExample, withoutEnglish, withoutEngine], everyElement(PronunciationResult.unavailable));
			expect(speech.spoken, isEmpty);
		});
	});

	group('LocalNotificationReminderScheduler.nextOccurrence', () {
		test('is later today, or tomorrow once the time has passed', () {
			// Arrange
			final time = ReminderTime(hour: 20, minute: 0);

			// Act & Assert
			expect(LocalNotificationReminderScheduler.nextOccurrence(DateTime(2026, 12, 1, 9), time), DateTime(2026, 12, 1, 20));
			expect(LocalNotificationReminderScheduler.nextOccurrence(DateTime(2026, 12, 1, 20), time), DateTime(2026, 12, 2, 20));
			expect(LocalNotificationReminderScheduler.nextOccurrence(DateTime(2026, 12, 31, 21), time), DateTime(2027, 1, 1, 20));
		});
	});

	test('schema v1 databases are upgraded to v2 without losing data', () async {
		// Arrange: build a current database, then turn it back into v1
		final dir = await Directory.systemTemp.createTemp('word_monster_migration_');
		addTearDown(() => dir.delete(recursive: true));
		final file = File('${dir.path}/app.db');
		final current = AppDatabase(NativeDatabase(file));
		await DriftLearnerRepository(current).save(Learner.createDefault()..rename('Kirk'));
		await current.close();
		final raw = sqlite.sqlite3.open(file.path);
		raw
			..execute('ALTER TABLE learners DROP COLUMN reminder_enabled;')
			..execute('PRAGMA user_version = 1;');
		raw.close();

		// Act
		final upgraded = AppDatabase(NativeDatabase(file));
		addTearDown(upgraded.close);
		final loaded = await DriftLearnerRepository(upgraded).load();

		// Assert
		expect(loaded.displayName, 'Kirk');
		expect(loaded.settings.reminderEnabled, isFalse);
		final version = await upgraded.customSelect('PRAGMA user_version').getSingle();
		expect(version.read<int>('user_version'), 2);
	});
}

final class _FakeAudio implements AudioBackend {
	final List<String> played = <String>[];
	bool failNext = false;

	@override
	Future<void> playFile(String path) async {
		if (failNext) {
			failNext = false;
			throw StateError('player failed');
		}
		played.add(path);
	}
}

final class _FakeSpeech implements SpeechBackend {
	bool available = true;
	final List<String> spoken = <String>[];

	@override
	bool get isAvailable => available;

	@override
	Future<void> speak(String text) async => spoken.add(text);
}
