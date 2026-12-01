/// A learning day in local time that rolls over at [dayStartHour] (04:00),
/// so late-night study before 04:00 still counts toward the previous day.
final class StudyDay implements Comparable<StudyDay> {
	StudyDay._(int year, int month, int day) : date = DateTime(year, month, day);

	/// Creates the study day containing [now] (converted to local time).
	factory StudyDay.of(DateTime now) {
		final local = now.toLocal();
		final calendarDay = local.hour < dayStartHour ? local.day - 1 : local.day;
		// DateTime normalizes day 0 to the last day of the previous month.
		return StudyDay._(local.year, local.month, calendarDay);
	}

	/// The study day named by a calendar date (time of day is ignored).
	factory StudyDay.fromDate(DateTime date) => StudyDay._(date.year, date.month, date.day);

	/// Parses `YYYY-MM-DD` as produced by [toIsoDate]. Throws [FormatException].
	factory StudyDay.parseIsoDate(String value) {
		final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
		if (match == null) {
			throw FormatException('Invalid study day', value);
		}
		final day = StudyDay._(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
		if (day.toIsoDate() != value) {
			throw FormatException('Invalid calendar date', value);
		}
		return day;
	}

	static const int dayStartHour = 4;

	/// Local midnight of the calendar date that names this study day.
	final DateTime date;

	/// Inclusive start of the study day.
	DateTime get startsAt => DateTime(date.year, date.month, date.day, dayStartHour);

	/// Exclusive end of the study day (04:00 of the next calendar date).
	DateTime get endsAt => DateTime(date.year, date.month, date.day + 1, dayStartHour);

	StudyDay previous() => StudyDay._(date.year, date.month, date.day - 1);

	StudyDay next() => StudyDay._(date.year, date.month, date.day + 1);

	bool contains(DateTime instant) => !instant.isBefore(startsAt) && instant.isBefore(endsAt);

	@override
	int compareTo(StudyDay other) => date.compareTo(other.date);

	@override
	bool operator ==(Object other) =>
		other is StudyDay &&
		other.date.year == date.year &&
		other.date.month == date.month &&
		other.date.day == date.day;

	@override
	int get hashCode => Object.hash(date.year, date.month, date.day);

	/// `YYYY-MM-DD`; sorts chronologically as a string (used as a storage key).
	String toIsoDate() {
		final month = date.month.toString().padLeft(2, '0');
		final day = date.day.toString().padLeft(2, '0');
		return '${date.year.toString().padLeft(4, '0')}-$month-$day';
	}

	@override
	String toString() => 'StudyDay(${toIsoDate()})';
}
