import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:get_it/get_it.dart';

import '../../application/backup/backup_service.dart';
import '../../application/battle/battle_service.dart';
import '../../application/collection/collect_on_battle_finished_handler.dart';
import '../../application/collection/collection_service.dart';
import '../../application/deck/built_in_deck_provisioner.dart';
import '../../application/deck/deck_service.dart';
import '../../application/import/import_deck_service.dart';
import '../../application/learner/learner_service.dart';
import '../../application/ports/media_store.dart';
import '../../application/ports/player_level_reader.dart';
import '../../application/ports/pronunciation_player.dart';
import '../../application/ports/reminder_scheduler.dart';
import '../../application/ports/word_bank_source.dart';
import '../../application/progress/progress_event_handlers.dart';
import '../../application/progress/progress_query_service.dart';
import '../../application/study/review_recorder.dart';
import '../../application/study/study_service.dart';
import '../../domain/domain.dart';
import '../../infrastructure/anki/apkg_archive_reader.dart';
import '../../infrastructure/audio/linux_speech_backend.dart';
import '../../infrastructure/audio/pronunciation_player.dart';
import '../../infrastructure/backup/zip_backup_store.dart';
import '../../infrastructure/battle/in_memory_battle_session_repository.dart';
import '../../infrastructure/events/in_process_event_bus.dart';
import '../../infrastructure/ids/random_id_generator.dart';
import '../../infrastructure/media/file_media_store.dart';
import '../../infrastructure/monster/asset_monster_species_repository.dart';
import '../../infrastructure/notification/local_notification_reminder_scheduler.dart';
import '../../infrastructure/persistence/app_database.dart';
import '../../infrastructure/persistence/drift_card_repository.dart';
import '../../infrastructure/persistence/drift_deck_repository.dart';
import '../../infrastructure/persistence/drift_learner_progress_repository.dart';
import '../../infrastructure/persistence/drift_learner_repository.dart';
import '../../infrastructure/persistence/drift_monster_collection_repository.dart';
import '../../infrastructure/persistence/drift_review_log_repository.dart';
import '../../infrastructure/persistence/drift_stats_query.dart';
import '../../infrastructure/persistence/drift_unit_of_work.dart';
import '../../infrastructure/scheduling/fsrs_algorithm.dart';
import '../../infrastructure/time/system_clock.dart';
import '../../infrastructure/word_bank/asset_word_bank_source.dart';
import '../../presentation/backup/backup_file_gateway.dart';
import '../../presentation/import/apkg_file_picker.dart';

/// Composition root: the only place that knows every layer (OOD 1.1).
final GetIt locator = GetIt.instance;

/// Wires the object graph. [executor] is the encrypted database in production
/// and an in-memory database in tests; the optional overrides exist for tests.
Future<void> configureDependencies({
	required QueryExecutor executor,
	required String appDataPath,
	required String tempPath,
	Clock clock = const SystemClock(),
	SchedulingAlgorithm? algorithm,
	MonsterSpeciesRepository? species,
	ApkgFilePicker filePicker = const SystemApkgFilePicker(),
	PronunciationPlayer? pronunciation,
	ReminderScheduler? reminders,
	WordBankSource? wordBank,
	BackupFileGateway? backupFiles,
	Random? random,
}) async {
	await resetDependencies();

	final db = AppDatabase(executor);
	final cards = DriftCardRepository(db);
	final decks = DriftDeckRepository(db);
	final logs = DriftReviewLogRepository(db);
	final learner = DriftLearnerRepository(db);
	final progress = DriftLearnerProgressRepository(db);
	final monsterCollection = DriftMonsterCollectionRepository(db);
	final speciesRepository = species ?? AssetMonsterSpeciesRepository();
	final unitOfWork = DriftUnitOfWork(db);
	final eventBus = InProcessEventBus();
	final ids = RandomIdGenerator();
	final media = FileMediaStore(appDataPath);
	// Platform plugins are created only when no test double is supplied.
	final PronunciationPlayer pronunciationPlayer;
	if (pronunciation != null) {
		pronunciationPlayer = pronunciation;
	} else {
		final audioBackend = AudioplayersBackend();
		final speechBackend = Platform.isLinux
			? LinuxSpeechBackend(audio: audioBackend, tempPath: tempPath)
			: FlutterTtsBackend();
		pronunciationPlayer = AudioFirstPronunciationPlayer(media: media, audio: audioBackend, speech: speechBackend);
	}
	final reminderScheduler = reminders ?? LocalNotificationReminderScheduler();
	final learnerService = LearnerService(learner: learner, reminders: reminderScheduler, unitOfWork: unitOfWork);

	final recorder = ReviewRecorder(
		cards: cards,
		logs: logs,
		learner: learner,
		algorithm: algorithm ?? FsrsAlgorithm(),
		unitOfWork: unitOfWork,
		eventBus: eventBus,
		clock: clock,
	);
	final progressQuery = ProgressQueryService(progress: progress, stats: DriftStatsQuery(db), clock: clock);

	// Event subscriptions (OOD 2.5): all handlers run in the publisher's transaction.
	eventBus
		..subscribe(ProgressOnCardReviewedHandler(progress))
		..subscribe(ProgressOnBattleFinishedHandler(progress))
		..subscribe(ProgressOnDailyQueueCompletedHandler(progress))
		..subscribe(CollectOnBattleFinishedHandler(species: speciesRepository, collection: monsterCollection));

	locator
		..registerSingleton<AppDatabase>(db, dispose: (db) => db.close())
		..registerSingleton<Clock>(clock)
		..registerSingleton<MediaStore>(media)
		..registerSingleton<ApkgFilePicker>(filePicker)
		..registerSingleton<PronunciationPlayer>(pronunciationPlayer)
		..registerSingleton<LearnerService>(learnerService)
		..registerSingleton<BackupService>(BackupService(
			store: ZipBackupStore(db: db, media: media, appDataPath: appDataPath, clock: clock),
			learner: learnerService,
		))
		..registerSingleton<BackupFileGateway>(backupFiles ?? SystemBackupFileGateway(tempPath: tempPath))
		..registerSingleton<ProgressQueryService>(progressQuery)
		..registerSingleton<PlayerLevelReader>(progressQuery)
		..registerSingleton<StudyService>(StudyService(
			cards: cards,
			logs: logs,
			learner: learner,
			recorder: recorder,
			unitOfWork: unitOfWork,
			eventBus: eventBus,
			clock: clock,
		))
		..registerSingleton<DeckService>(DeckService(
			decks: decks,
			cards: cards,
			media: media,
			unitOfWork: unitOfWork,
			ids: ids,
		))
		..registerSingleton<BuiltInDeckProvisioner>(BuiltInDeckProvisioner(
			source: wordBank ?? AssetWordBankSource(),
			decks: decks,
			cards: cards,
			unitOfWork: unitOfWork,
			ids: ids,
		))
		..registerSingleton<ImportDeckService>(ImportDeckService(
			reader: ApkgArchiveReader(tempRootPath: tempPath),
			decks: decks,
			cards: cards,
			media: media,
			unitOfWork: unitOfWork,
			eventBus: eventBus,
			ids: ids,
			clock: clock,
		))
		..registerSingleton<BattleService>(BattleService(
			decks: decks,
			cards: cards,
			species: speciesRepository,
			sessions: InMemoryBattleSessionRepository(),
			playerLevel: progressQuery,
			factory: BattleSessionFactory(random: random),
			enemySelector: EnemySelector(random: random),
			recorder: recorder,
			unitOfWork: unitOfWork,
			eventBus: eventBus,
			ids: ids,
			clock: clock,
		))
		..registerSingleton<CollectionService>(
			CollectionService(species: speciesRepository, collection: monsterCollection),
		);
}

/// Disposes registered singletons (closes the database) and clears the locator.
Future<void> resetDependencies() => locator.reset();
