import '../battle/battle_finished.dart';
import '../battle/battle_session.dart';
import '../review/card_reviewed.dart';
import '../shared/player_level.dart';
import '../shared/study_day.dart';
import 'daily_activity.dart';
import 'exp_policy.dart';
import 'streak.dart';

/// Aggregate root: experience, level, streak and the activity of one study
/// day (E-11). Loaded for the study day of the event being applied, so the
/// unbounded history of daily activities is never held in memory.
final class LearnerProgress {
	LearnerProgress({
		required int totalExp,
		required Streak streak,
		required DailyActivity activity,
	})  : _totalExp = totalExp,
			_streak = streak,
			_activity = activity {
		if (totalExp < 0) {
			throw ArgumentError.value(totalExp, 'totalExp', 'must not be negative');
		}
	}

	/// First launch: no exp, no streak, empty activity for [day].
	factory LearnerProgress.initial(StudyDay day) =>
		LearnerProgress(totalExp: 0, streak: Streak.none(), activity: DailyActivity(day: day));

	int _totalExp;
	Streak _streak;
	final DailyActivity _activity;

	int get totalExp => _totalExp;
	Streak get streak => _streak;

	/// Activity of the study day this progress was loaded for.
	DailyActivity get activity => _activity;

	PlayerLevel get level => PlayerLevel.fromTotalExp(_totalExp);

	int streakAsOf(StudyDay today) => _streak.currentAsOf(today);

	/// Every answer counts toward activity, exp (BR-07) and streak (BR-06).
	void recordReview(CardReviewed event, ExpPolicy policy) {
		final correct = event.rating.isCorrect;
		_activityFor(event.studyDay).addReview(isCorrect: correct, wasNew: event.wasNew);
		_totalExp += correct ? policy.perCorrectAnswer : policy.perWrongAnswer;
		_streak = _streak.registerActivity(event.studyDay);
	}

	/// Battle bonus on top of the per-answer exp already granted.
	void recordBattle(BattleFinished event, ExpPolicy policy) {
		_activityFor(event.studyDay).addBattle();
		_totalExp += event.result == BattleStatus.won ? policy.battleWon : policy.battleNotWon;
		_streak = _streak.registerActivity(event.studyDay);
	}

	/// Grants the daily-queue bonus at most once per study day.
	/// Returns whether the bonus was granted.
	bool recordDailyQueueCompleted(StudyDay day, ExpPolicy policy) {
		if (!_activityFor(day).markDailyQueueCompleted()) {
			return false;
		}
		_totalExp += policy.dailyQueueCompleted;
		return true;
	}

	DailyActivity _activityFor(StudyDay day) {
		if (day != _activity.day) {
			throw ArgumentError('Progress was loaded for ${_activity.day}, not for $day');
		}
		return _activity;
	}
}
