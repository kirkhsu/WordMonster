import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

void main() {
	final day1 = StudyDay.fromDate(DateTime(2026, 12, 1));
	final day2 = day1.next();
	final day4 = day2.next().next();

	CardReviewed reviewed(StudyDay day, Rating rating, {bool wasNew = false}) => CardReviewed(
		cardId: const CardId('c'),
		rating: rating,
		source: ReviewSource.study,
		wasNew: wasNew,
		studyDay: day,
		occurredAt: day.startsAt.add(const Duration(hours: 6)),
	);

	BattleFinished battle(StudyDay day, BattleStatus result) => BattleFinished(
		sessionId: const BattleSessionId('b'),
		result: result,
		enemySpeciesId: const SpeciesId('inkblot'),
		correctCount: 5,
		questionCount: 6,
		studyDay: day,
		occurredAt: day.startsAt,
	);

	group('Streak (BR-06)', () {
		test('grows on consecutive days, ignores repeats and restarts after a gap', () {
			// Arrange
			var streak = Streak.none();

			// Act
			streak = streak.registerActivity(day1).registerActivity(day1).registerActivity(day2);
			final afterGap = streak.registerActivity(day4);

			// Assert
			expect(streak.current, 2);
			expect(afterGap.current, 1);
			expect(afterGap.longest, 2);
			expect(afterGap.lastActiveDay, day4);
		});

		test('ignores a late event for an earlier day', () {
			// Arrange
			final streak = Streak.none().registerActivity(day2);

			// Act
			final result = streak.registerActivity(day1);

			// Assert
			expect(result, same(streak));
		});

		test('is still alive the day after, and broken after a missed day', () {
			// Arrange
			final streak = Streak.none().registerActivity(day1).registerActivity(day2);

			// Act & Assert
			expect(streak.currentAsOf(day2), 2);
			expect(streak.currentAsOf(day2.next()), 2);
			expect(streak.currentAsOf(day4), 0);
			expect(Streak.none().currentAsOf(day1), 0);
		});

		test('rejects inconsistent values', () {
			// Arrange & Act & Assert
			expect(() => Streak(current: 3, longest: 2, lastActiveDay: day1), throwsArgumentError);
			expect(() => Streak(current: 0, longest: 1, lastActiveDay: null), throwsArgumentError);
		});
	});

	group('LearnerProgress (BR-07)', () {
		test('records answers: exp per correct and wrong answer, activity and streak', () {
			// Arrange
			final progress = LearnerProgress.initial(day1);

			// Act
			progress
				..recordReview(reviewed(day1, Rating.good, wasNew: true), ExpPolicy.defaults)
				..recordReview(reviewed(day1, Rating.again), ExpPolicy.defaults);

			// Assert
			expect(progress.totalExp, 3);
			expect(progress.activity.reviewCount, 2);
			expect(progress.activity.correctCount, 1);
			expect(progress.activity.newCardCount, 1);
			expect(progress.streakAsOf(day1), 1);
		});

		test('adds a battle bonus depending on the result', () {
			// Arrange
			final progress = LearnerProgress.initial(day1);

			// Act
			progress
				..recordBattle(battle(day1, BattleStatus.won), ExpPolicy.defaults)
				..recordBattle(battle(day1, BattleStatus.lost), ExpPolicy.defaults);

			// Assert
			expect(progress.totalExp, 25);
			expect(progress.activity.battleCount, 2);
		});

		test('grants the daily queue bonus only once per day', () {
			// Arrange
			final progress = LearnerProgress.initial(day1);

			// Act
			final first = progress.recordDailyQueueCompleted(day1, ExpPolicy.defaults);
			final second = progress.recordDailyQueueCompleted(day1, ExpPolicy.defaults);

			// Assert
			expect(first, isTrue);
			expect(second, isFalse);
			expect(progress.totalExp, 10);
		});

		test('levels up along the shared curve', () {
			// Arrange & Act
			final progress = LearnerProgress(totalExp: 300, streak: Streak.none(), activity: DailyActivity(day: day1));

			// Assert
			expect(progress.level, PlayerLevel(3));
		});

		test('rejects events for a day other than the loaded one', () {
			// Arrange
			final progress = LearnerProgress.initial(day1);

			// Act & Assert
			expect(() => progress.recordReview(reviewed(day2, Rating.good), ExpPolicy.defaults), throwsArgumentError);
		});
	});

	group('DailyActivity', () {
		test('rejects negative or inconsistent counters', () {
			// Arrange & Act & Assert
			expect(() => DailyActivity(day: day1, reviewCount: -1), throwsArgumentError);
			expect(() => DailyActivity(day: day1, reviewCount: 1, correctCount: 2), throwsArgumentError);
		});
	});

	group('StudyDay ISO dates', () {
		test('round-trips and rejects invalid dates', () {
			// Arrange & Act & Assert
			expect(StudyDay.parseIsoDate(day1.toIsoDate()), day1);
			expect(day1.toIsoDate(), '2026-12-01');
			expect(() => StudyDay.parseIsoDate('2026-02-30'), throwsFormatException);
			expect(() => StudyDay.parseIsoDate('2026-1-1'), throwsFormatException);
		});
	});
}
