import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/progress/progress_event_handlers.dart';
import 'package:word_monster/application/progress/progress_query_service.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_progress_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_stats_query.dart';

import '../../helpers/card_fixtures.dart';
import '../study/study_test_context.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);
	final today = StudyDay.of(now);
	late StudyTestContext context;
	late DriftLearnerProgressRepository progress;
	late ProgressQueryService query;

	setUp(() {
		context = StudyTestContext(now: now);
		progress = DriftLearnerProgressRepository(context.db);
		context.eventBus
			..subscribe(ProgressOnCardReviewedHandler(progress))
			..subscribe(ProgressOnBattleFinishedHandler(progress))
			..subscribe(ProgressOnDailyQueueCompletedHandler(progress));
		query = ProgressQueryService(progress: progress, stats: DriftStatsQuery(context.db), clock: context.clock);
	});

	tearDown(() => context.close());

	group('event handlers', () {
		test('an answer updates exp, activity and streak in the same transaction', () async {
			// Arrange
			await context.cards.save(newTestCard(id: 'a'));

			// Act
			await context.recorder.record(const CardId('a'), Rating.good, ReviewSource.study);

			// Assert
			final summary = await query.getSummary();
			expect(summary.totalExp, ExpPolicy.defaults.perCorrectAnswer);
			expect(summary.today.reviewCount, 1);
			expect(summary.today.newCardCount, 1);
			expect(summary.currentStreak, 1);
		});

		test('the daily-queue bonus is granted once even if completion is reported twice', () async {
			// Arrange & Act
			await context.studyService.completeDailyQueue();
			await context.studyService.completeDailyQueue();

			// Assert
			final summary = await query.getSummary();
			expect(summary.totalExp, ExpPolicy.defaults.dailyQueueCompleted);
			expect(summary.today.dailyQueueCompleted, isTrue);
		});

		test('a finished battle adds its bonus', () async {
			// Arrange
			final event = BattleFinished(
				sessionId: const BattleSessionId('b'),
				result: BattleStatus.won,
				enemySpeciesId: const SpeciesId('inkblot'),
				correctCount: 5,
				questionCount: 5,
				studyDay: today,
				occurredAt: now,
			);

			// Act
			await context.unitOfWork.run(() => context.eventBus.publishAll([event]));

			// Assert
			final summary = await query.getSummary();
			expect(summary.totalExp, ExpPolicy.defaults.battleWon);
			expect(summary.today.battleCount, 1);
		});
	});

	group('ProgressQueryService', () {
		test('summary splits exp into the current level and reports a live streak', () async {
			// Arrange
			await progress.save(LearnerProgress(
				totalExp: 350,
				streak: Streak(current: 4, longest: 9, lastActiveDay: today.previous()),
				activity: DailyActivity(day: today),
			));

			// Act
			final summary = await query.getSummary();

			// Assert
			expect(summary.level, PlayerLevel(3));
			expect(summary.expIntoLevel, 50);
			expect(summary.expToNextLevel, 250);
			expect(summary.currentStreak, 4);
			expect(summary.longestStreak, 9);
			expect(await query.currentLevel(), PlayerLevel(3));
		});

		test('summary reports a broken streak as zero', () async {
			// Arrange
			await progress.save(LearnerProgress(
				totalExp: 0,
				streak: Streak(current: 4, longest: 4, lastActiveDay: today.previous().previous()),
				activity: DailyActivity(day: today),
			));

			// Act
			final summary = await query.getSummary();

			// Assert
			expect(summary.currentStreak, 0);
			expect(summary.longestStreak, 4);
		});

		test('activity history fills days without activity with zeros', () async {
			// Arrange
			await context.cards.save(newTestCard(id: 'a'));
			await context.recorder.record(const CardId('a'), Rating.good, ReviewSource.study);

			// Act
			final history = await query.getActivityHistory(today.previous().previous(), today);

			// Assert
			expect(history.map((a) => a.reviewCount), [0, 0, 1]);
		});

		test('mastery distribution and forecast come from the stats query', () async {
			// Arrange
			await context.cards.saveAll([newTestCard(id: 'n'), reviewTestCard(id: 'r', dueAt: DateTime(2026, 11, 30))]);

			// Act
			final mastery = await query.getMasteryDistribution(deckId: testDeckId);
			final forecast = await query.getDueForecast(7);

			// Assert
			expect(mastery.total, 2);
			expect(forecast, hasLength(7));
			expect(forecast.first.dueCount, 1);
		});

		test('rejects invalid ranges', () async {
			// Arrange & Act & Assert
			expect(() => query.getDueForecast(0), throwsArgumentError);
			expect(() => query.getDueForecast(ProgressQueryService.maxRangeDays + 1), throwsArgumentError);
			await expectLater(query.getActivityHistory(today, today.previous()), throwsArgumentError);
		});
	});
}
