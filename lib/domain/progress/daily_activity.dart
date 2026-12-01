import '../shared/study_day.dart';

/// Activity counters of one study day (E-12).
final class DailyActivity {
	DailyActivity({
		required this.day,
		int reviewCount = 0,
		int newCardCount = 0,
		int battleCount = 0,
		int correctCount = 0,
		bool dailyQueueCompleted = false,
	})  : _reviewCount = reviewCount,
			_newCardCount = newCardCount,
			_battleCount = battleCount,
			_correctCount = correctCount,
			_dailyQueueCompleted = dailyQueueCompleted {
		if (reviewCount < 0 || newCardCount < 0 || battleCount < 0 || correctCount < 0) {
			throw ArgumentError('activity counters must not be negative');
		}
		if (correctCount > reviewCount || newCardCount > reviewCount) {
			throw ArgumentError('correct and new counts cannot exceed the review count');
		}
	}

	final StudyDay day;
	int _reviewCount;
	int _newCardCount;
	int _battleCount;
	int _correctCount;
	bool _dailyQueueCompleted;

	int get reviewCount => _reviewCount;
	int get newCardCount => _newCardCount;
	int get battleCount => _battleCount;
	int get correctCount => _correctCount;
	bool get dailyQueueCompleted => _dailyQueueCompleted;

	void addReview({required bool isCorrect, required bool wasNew}) {
		_reviewCount++;
		if (isCorrect) {
			_correctCount++;
		}
		if (wasNew) {
			_newCardCount++;
		}
	}

	void addBattle() {
		_battleCount++;
	}

	/// Returns true only the first time on this day (reward once, Q-K).
	bool markDailyQueueCompleted() {
		if (_dailyQueueCompleted) {
			return false;
		}
		_dailyQueueCompleted = true;
		return true;
	}
}
