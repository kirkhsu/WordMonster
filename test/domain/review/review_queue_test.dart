import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

void main() {
	final day = StudyDay.of(DateTime(2026, 12, 1, 10));
	const a = CardId('a');
	const b = CardId('b');
	const c = CardId('c');

	ReviewQueue queueOf(List<CardId> ids) =>
		ReviewQueue(type: QueueType.daily, day: day, cardIds: ids);

	group('ReviewQueue', () {
		test('removes duplicates and keeps the original order', () {
			// Arrange & Act
			final queue = queueOf([a, b, a, c]);

			// Assert
			expect(queue.remaining, 3);
			expect(queue.nextCardId(), a);
		});

		test('advances and completes after every card is reviewed', () {
			// Arrange
			final queue = queueOf([a, b]);

			// Act
			queue.onReviewed(a, DateTime(2026, 12, 5));
			queue.onReviewed(b, null);

			// Assert
			expect(queue.isCompleted, isTrue);
			expect(queue.nextCardId(), isNull);
		});

		test('re-appends a card rescheduled within the same study day', () {
			// Arrange
			final queue = queueOf([a, b]);

			// Act
			queue.onReviewed(a, DateTime(2026, 12, 1, 10, 10));

			// Assert
			expect(queue.remaining, 2);
			queue.onReviewed(b, null);
			expect(queue.nextCardId(), a);
		});

		test('does not re-append a card due at or after the end of the study day', () {
			// Arrange
			final queue = queueOf([a]);

			// Act
			queue.onReviewed(a, day.endsAt);

			// Assert
			expect(queue.isCompleted, isTrue);
		});

		test('throws StateError when reviewing a card out of order', () {
			// Arrange
			final queue = queueOf([a, b]);

			// Act
			void reviewOutOfOrder() => queue.onReviewed(b, null);

			// Assert
			expect(reviewOutOfOrder, throwsStateError);
		});

		test('throws StateError when reviewing on an empty queue', () {
			// Arrange
			final queue = queueOf([]);

			// Act
			void reviewOnEmpty() => queue.onReviewed(a, null);

			// Assert
			expect(queue.isCompleted, isTrue);
			expect(reviewOnEmpty, throwsStateError);
		});
	});
}
