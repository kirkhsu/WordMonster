import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/test_doubles.dart';
import 'study_test_context.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);
	late StudyTestContext context;

	setUp(() => context = StudyTestContext(now: now));
	tearDown(() => context.close());

	test('saves the card, appends the log and dispatches CardReviewed in one call', () async {
		// Arrange
		await context.cards.save(newTestCard(id: 'a'));
		final handler = RecordingHandler<CardReviewed>();
		context.eventBus.subscribe(handler);

		// Act
		final result = await context.recorder.record(const CardId('a'), Rating.good, ReviewSource.study);

		// Assert
		expect(result.affectsSchedule, isTrue);
		expect(result.nextDueAt, now.add(const Duration(days: 3)));
		final stored = await context.cards.findById(const CardId('a'));
		expect(stored!.state, CardState.review);
		final histories = await context.logs.findRecentHistories(null, 10);
		expect(histories.single.logs.single.stateBefore, CardState.newCard);
		expect(handler.received.single.wasNew, isTrue);
	});

	test("uses the learner's desired retention", () async {
		// Arrange
		await context.setSettings(desiredRetention: 0.8);
		await context.cards.save(newTestCard(id: 'a'));

		// Act
		await context.recorder.record(const CardId('a'), Rating.good, ReviewSource.study);

		// Assert
		expect(context.algorithm.lastDesiredRetention, 0.8);
	});

	test('only logs a correct battle answer on a card that is not due (BR-04)', () async {
		// Arrange
		final dueAt = DateTime(2026, 12, 10);
		await context.cards.save(reviewTestCard(id: 'a', dueAt: dueAt));

		// Act
		final result = await context.recorder.record(const CardId('a'), Rating.good, ReviewSource.battle);

		// Assert
		expect(result.affectsSchedule, isFalse);
		expect(result.nextDueAt, isNull);
		expect((await context.cards.findById(const CardId('a')))!.dueAt, dueAt);
		final log = (await context.logs.findRecentHistories(null, 10)).single.logs.single;
		expect(log.source, ReviewSource.battle);
		expect(log.affectsSchedule, isFalse);
	});

	test('throws CardNotFoundException and writes nothing for an unknown card', () async {
		// Arrange & Act
		final attempt = context.recorder.record(const CardId('missing'), Rating.good, ReviewSource.study);

		// Assert
		await expectLater(attempt, throwsA(isA<CardNotFoundException>()));
		expect(await context.logs.findRecentHistories(null, 10), isEmpty);
	});

	test('rolls back the card and the log when an event handler fails (NFR-03)', () async {
		// Arrange
		await context.cards.save(newTestCard(id: 'a'));
		context.eventBus.subscribe(RecordingHandler<CardReviewed>(failWith: StateError('handler failed')));

		// Act
		final attempt = context.recorder.record(const CardId('a'), Rating.good, ReviewSource.study);

		// Assert
		await expectLater(attempt, throwsStateError);
		expect((await context.cards.findById(const CardId('a')))!.state, CardState.newCard);
		expect(await context.logs.findRecentHistories(null, 10), isEmpty);
	});
}
