import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

void main() {
	group('StudyDay.of', () {
		test('returns the same calendar date after the 04:00 boundary', () {
			// Arrange
			final now = DateTime(2026, 12, 1, 10, 30);

			// Act
			final day = StudyDay.of(now);

			// Assert
			expect(day.date, DateTime(2026, 12, 1));
		});

		test('treats 03:59 as part of the previous study day', () {
			// Arrange
			final now = DateTime(2026, 12, 1, 3, 59);

			// Act
			final day = StudyDay.of(now);

			// Assert
			expect(day.date, DateTime(2026, 11, 30));
		});

		test('treats exactly 04:00 as the start of a new study day', () {
			// Arrange
			final now = DateTime(2026, 12, 1, 4);

			// Act
			final day = StudyDay.of(now);

			// Assert
			expect(day.date, DateTime(2026, 12, 1));
		});

		test('rolls back across a year boundary before 04:00', () {
			// Arrange
			final now = DateTime(2027, 1, 1, 2);

			// Act
			final day = StudyDay.of(now);

			// Assert
			expect(day.date, DateTime(2026, 12, 31));
		});
	});

	group('StudyDay range and navigation', () {
		test('starts at 04:00 and ends at 04:00 the next day', () {
			// Arrange
			final day = StudyDay.of(DateTime(2026, 12, 1, 12));

			// Act
			final startsAt = day.startsAt;
			final endsAt = day.endsAt;

			// Assert
			expect(startsAt, DateTime(2026, 12, 1, 4));
			expect(endsAt, DateTime(2026, 12, 2, 4));
			expect(day.contains(DateTime(2026, 12, 2, 3, 59)), isTrue);
			expect(day.contains(DateTime(2026, 12, 2, 4)), isFalse);
		});

		test('previous and next cross month boundaries', () {
			// Arrange
			final day = StudyDay.of(DateTime(2026, 3, 1, 12));

			// Act
			final previous = day.previous();
			final next = previous.next();

			// Assert
			expect(previous.date, DateTime(2026, 2, 28));
			expect(next, day);
		});

		test('equal days compare equal and share a hash code', () {
			// Arrange
			final morning = StudyDay.of(DateTime(2026, 12, 1, 8));
			final lateNight = StudyDay.of(DateTime(2026, 12, 2, 1));

			// Act
			final areEqual = morning == lateNight;

			// Assert
			expect(areEqual, isTrue);
			expect(morning.hashCode, lateNight.hashCode);
			expect(morning.compareTo(morning.next()), lessThan(0));
		});
	});
}
