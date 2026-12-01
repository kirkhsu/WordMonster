import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_progress_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_stats_query.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/test_doubles.dart';

void main() {
	final today = StudyDay.fromDate(DateTime(2026, 12, 1));
	late AppDatabase db;

	setUp(() => db = newTestDatabase());
	tearDown(() => db.close());

	group('DriftLearnerProgressRepository', () {
		test('returns initial progress, then round-trips totals and per-day activity', () async {
			// Arrange
			final repository = DriftLearnerProgressRepository(db);
			final initial = await repository.load(today);
			initial.recordDailyQueueCompleted(today, ExpPolicy.defaults);
			initial.activity.addReview(isCorrect: true, wasNew: true);

			// Act
			await repository.save(initial);
			final loadedToday = await repository.load(today);
			final loadedTomorrow = await repository.load(today.next());

			// Assert
			expect(initial.totalExp, 10);
			expect(loadedToday.totalExp, 10);
			expect(loadedToday.activity.dailyQueueCompleted, isTrue);
			expect(loadedToday.activity.newCardCount, 1);
			expect(loadedTomorrow.totalExp, 10);
			expect(loadedTomorrow.activity.reviewCount, 0);
		});

		test('round-trips the streak', () async {
			// Arrange
			final repository = DriftLearnerProgressRepository(db);
			final progress = LearnerProgress(
				totalExp: 5,
				streak: Streak(current: 3, longest: 7, lastActiveDay: today),
				activity: DailyActivity(day: today),
			);

			// Act
			await repository.save(progress);
			final loaded = await repository.load(today);

			// Assert
			expect(loaded.streak.current, 3);
			expect(loaded.streak.longest, 7);
			expect(loaded.streak.lastActiveDay, today);
		});
	});

	group('DriftStatsQuery', () {
		test('counts cards per mastery level, optionally per deck', () async {
			// Arrange
			await DriftCardRepository(db).saveAll([
				newTestCard(id: 'n1'),
				newTestCard(id: 'n2'),
				reviewTestCard(id: 'l', dueAt: DateTime(2026, 12, 2), scheduledDays: 0, state: CardState.learning),
				reviewTestCard(id: 'y', dueAt: DateTime(2026, 12, 2), scheduledDays: 20),
				reviewTestCard(id: 'm', dueAt: DateTime(2026, 12, 2), scheduledDays: 21),
				reviewTestCard(id: 'other', deckId: const DeckId('deck-2'), dueAt: DateTime(2026, 12, 2), scheduledDays: 30),
			]);
			final stats = DriftStatsQuery(db);

			// Act
			final deck = await stats.countByMastery(testDeckId);
			final all = await stats.countByMastery(null);

			// Assert
			expect([deck.newCount, deck.learningCount, deck.youngCount, deck.matureCount], [2, 1, 1, 1]);
			expect(deck.completion, closeTo(0.6, 1e-9));
			expect(all.matureCount, 2);
			expect(all.total, 6);
		});

		test('forecasts due cards per study day, folding overdue cards into today', () async {
			// Arrange
			await DriftCardRepository(db).saveAll([
				reviewTestCard(id: 'overdue', dueAt: DateTime(2026, 11, 25)),
				reviewTestCard(id: 'today-late-night', dueAt: DateTime(2026, 12, 2, 3, 30)),
				reviewTestCard(id: 'tomorrow', dueAt: DateTime(2026, 12, 2, 4)),
				reviewTestCard(id: 'beyond', dueAt: DateTime(2026, 12, 10)),
				newTestCard(id: 'new'),
			]);

			// Act
			final forecast = await DriftStatsQuery(db).dueCountsByDay(today, 3);

			// Assert
			expect(forecast.map((e) => e.day), [today, today.next(), today.next().next()]);
			expect(forecast.map((e) => e.dueCount), [2, 1, 0]);
		});

		test('returns stored activities within the range, oldest first', () async {
			// Arrange
			final repository = DriftLearnerProgressRepository(db);
			for (final day in [today.previous(), today, today.next()]) {
				final progress = await repository.load(day);
				progress.activity.addBattle();
				await repository.save(progress);
			}

			// Act
			final activities = await DriftStatsQuery(db).activities(today, today.next());

			// Assert
			expect(activities.map((a) => a.day), [today, today.next()]);
		});
	});
}
