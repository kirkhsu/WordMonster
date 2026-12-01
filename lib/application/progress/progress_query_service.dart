import '../../domain/domain.dart';
import '../ports/player_level_reader.dart';
import '../ports/stats_query.dart';

/// Header data for the progress screen (FR-09).
final class ProgressSummary {
	const ProgressSummary({
		required this.level,
		required this.totalExp,
		required this.expIntoLevel,
		required this.expToNextLevel,
		required this.currentStreak,
		required this.longestStreak,
		required this.today,
	});

	final PlayerLevel level;
	final int totalExp;

	/// Exp earned since reaching [level].
	final int expIntoLevel;

	/// Exp still needed for the next level (0 at the maximum level).
	final int expToNextLevel;
	final int currentStreak;
	final int longestStreak;
	final DailyActivity today;
}

/// Read side of progress and statistics (FR-09, FR-10). Also serves the
/// learner's level to battles (PlayerLevelReader, OOD C-15).
final class ProgressQueryService implements PlayerLevelReader {
	ProgressQueryService({
		required LearnerProgressRepository progress,
		required StatsQuery stats,
		required Clock clock,
	})  : _progress = progress,
			_stats = stats,
			_clock = clock;

	/// Longest range the statistics screen may request at once.
	static const int maxRangeDays = 366;

	final LearnerProgressRepository _progress;
	final StatsQuery _stats;
	final Clock _clock;

	Future<ProgressSummary> getSummary() async {
		final today = StudyDay.of(_clock.now());
		final progress = await _progress.load(today);
		final level = progress.level;
		final levelStart = PlayerLevel.expRequiredFor(level.value);
		final atMax = level.value == PlayerLevel.maxLevel;
		return ProgressSummary(
			level: level,
			totalExp: progress.totalExp,
			expIntoLevel: progress.totalExp - levelStart,
			expToNextLevel: atMax ? 0 : PlayerLevel.expRequiredFor(level.value + 1) - progress.totalExp,
			currentStreak: progress.streakAsOf(today),
			longestStreak: progress.streak.longest,
			today: progress.activity,
		);
	}

	@override
	Future<PlayerLevel> currentLevel() async => (await _progress.load(StudyDay.of(_clock.now()))).level;

	/// [deckId] null means all decks.
	Future<MasteryDistribution> getMasteryDistribution({DeckId? deckId}) => _stats.countByMastery(deckId);

	/// Due cards for today (including overdue) and the following days.
	Future<List<DueForecastEntry>> getDueForecast(int days) {
		_checkRange(days);
		return _stats.dueCountsByDay(StudyDay.of(_clock.now()), days);
	}

	/// One entry per day from [from] to [to] (inclusive); days without
	/// activity are filled with zeros so charts get a continuous series.
	Future<List<DailyActivity>> getActivityHistory(StudyDay from, StudyDay to) async {
		if (to.compareTo(from) < 0) {
			throw ArgumentError('to must not be before from');
		}
		final stored = {for (final activity in await _stats.activities(from, to)) activity.day: activity};
		final history = <DailyActivity>[];
		for (var day = from; day.compareTo(to) <= 0; day = day.next()) {
			if (history.length == maxRangeDays) {
				throw ArgumentError('range exceeds $maxRangeDays days');
			}
			history.add(stored[day] ?? DailyActivity(day: day));
		}
		return history;
	}

	static void _checkRange(int days) {
		if (days < 1 || days > maxRangeDays) {
			throw ArgumentError.value(days, 'days', 'must be within [1, $maxRangeDays]');
		}
	}
}
