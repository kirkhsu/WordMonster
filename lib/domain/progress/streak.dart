import '../shared/study_day.dart';

/// Consecutive study days (BR-06). Immutable.
///
/// Invariants: 0 <= current <= longest; [lastActiveDay] is null iff the
/// learner never studied (then current == longest == 0).
final class Streak {
	Streak({required this.current, required this.longest, required this.lastActiveDay}) {
		if (current < 0 || current > longest) {
			throw ArgumentError('Streak must satisfy 0 <= current <= longest');
		}
		if ((lastActiveDay == null) != (longest == 0)) {
			throw ArgumentError('lastActiveDay must be set if and only if the learner has studied');
		}
	}

	factory Streak.none() => Streak(current: 0, longest: 0, lastActiveDay: null);

	final int current;
	final int longest;
	final StudyDay? lastActiveDay;

	/// Counts [day] as studied. Same day: unchanged; the next day: +1;
	/// after a gap: restarts at 1. An earlier day (late event) is ignored.
	Streak registerActivity(StudyDay day) {
		final last = lastActiveDay;
		if (last != null && day.compareTo(last) <= 0) {
			return this;
		}
		final next = last != null && day == last.next() ? current + 1 : 1;
		return Streak(current: next, longest: next > longest ? next : longest, lastActiveDay: day);
	}

	/// The streak as seen on [today]: still alive if the learner studied today
	/// or yesterday (today's session may not have happened yet), else 0.
	int currentAsOf(StudyDay today) {
		final last = lastActiveDay;
		if (last == null) {
			return 0;
		}
		return last == today || last == today.previous() ? current : 0;
	}
}
