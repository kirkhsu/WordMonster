import 'package:word_monster/application/study/review_recorder.dart';
import 'package:word_monster/application/study/study_service.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/events/in_process_event_bus.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_review_log_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_unit_of_work.dart';

import '../../helpers/fake_scheduling_algorithm.dart';
import '../../helpers/test_doubles.dart';

/// Real repositories on an in-memory database, with a fake algorithm and a
/// fixed clock, wired the same way as the production composition root.
final class StudyTestContext {
	StudyTestContext({required DateTime now, FakeSchedulingAlgorithm? algorithm})
		: db = newTestDatabase(),
			clock = FixedClock(now),
			algorithm = algorithm ?? FakeSchedulingAlgorithm(),
			eventBus = InProcessEventBus() {
		cards = DriftCardRepository(db);
		logs = DriftReviewLogRepository(db);
		learner = DriftLearnerRepository(db);
		unitOfWork = DriftUnitOfWork(db);
		recorder = ReviewRecorder(
			cards: cards,
			logs: logs,
			learner: learner,
			algorithm: this.algorithm,
			unitOfWork: unitOfWork,
			eventBus: eventBus,
			clock: clock,
		);
		studyService = StudyService(
			cards: cards,
			logs: logs,
			learner: learner,
			recorder: recorder,
			unitOfWork: unitOfWork,
			eventBus: eventBus,
			clock: clock,
		);
	}

	final AppDatabase db;
	final FixedClock clock;
	final FakeSchedulingAlgorithm algorithm;
	final InProcessEventBus eventBus;
	late final DriftCardRepository cards;
	late final DriftReviewLogRepository logs;
	late final DriftLearnerRepository learner;
	late final DriftUnitOfWork unitOfWork;
	late final ReviewRecorder recorder;
	late final StudyService studyService;

	Future<void> setSettings({int dailyNewLimit = 20, double desiredRetention = 0.9}) async {
		final current = await learner.load();
		current.updateSettings(StudySettings(
			dailyNewLimit: dailyNewLimit,
			desiredRetention: desiredRetention,
			reminderTime: ReminderTime(hour: 20, minute: 0),
			weakWindowSize: 10,
			weakThreshold: 0.4,
		));
		await learner.save(current);
	}

	Future<void> close() => db.close();
}
