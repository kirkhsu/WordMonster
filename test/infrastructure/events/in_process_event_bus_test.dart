import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/events/in_process_event_bus.dart';

import '../../helpers/test_doubles.dart';

void main() {
	final day = StudyDay.of(DateTime(2026, 12, 1, 10));
	final reviewed = CardReviewed(
		cardId: const CardId('a'),
		rating: Rating.good,
		source: ReviewSource.study,
		wasNew: false,
		studyDay: day,
		occurredAt: DateTime(2026, 12, 1, 10),
	);
	final completed = DailyQueueCompleted(studyDay: day, occurredAt: DateTime(2026, 12, 1, 11));

	test('delivers each event only to handlers of its type', () async {
		// Arrange
		final bus = InProcessEventBus();
		final reviewHandler = RecordingHandler<CardReviewed>();
		final completedHandler = RecordingHandler<DailyQueueCompleted>();
		final allHandler = RecordingHandler<DomainEvent>();
		bus
			..subscribe(reviewHandler)
			..subscribe(completedHandler)
			..subscribe(allHandler);

		// Act
		await bus.publishAll([reviewed, completed]);

		// Assert
		expect(reviewHandler.received, [reviewed]);
		expect(completedHandler.received, [completed]);
		expect(allHandler.received, [reviewed, completed]);
	});

	test('propagates a handler error and stops further dispatch', () async {
		// Arrange
		final bus = InProcessEventBus();
		final failing = RecordingHandler<CardReviewed>(failWith: StateError('handler failed'));
		final next = RecordingHandler<CardReviewed>();
		bus
			..subscribe(failing)
			..subscribe(next);

		// Act
		final attempt = bus.publishAll([reviewed]);

		// Assert
		await expectLater(attempt, throwsStateError);
		expect(next.received, isEmpty);
	});

	test('does nothing for an empty event list', () async {
		// Arrange
		final bus = InProcessEventBus();
		final handler = RecordingHandler<DomainEvent>();
		bus.subscribe(handler);

		// Act
		await bus.publishAll(const []);

		// Assert
		expect(handler.received, isEmpty);
	});
}
