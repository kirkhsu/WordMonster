import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/test_doubles.dart';
import 'study_test_context.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);
	const otherDeck = DeckId('deck-2');
	late StudyTestContext context;

	setUp(() => context = StudyTestContext(now: now));
	tearDown(() => context.close());

	List<String> idsOf(ReviewQueue queue) {
		final ids = <String>[];
		var next = queue.nextCardId();
		while (next != null) {
			ids.add(next.value);
			queue.onReviewed(next, null);
			next = queue.nextCardId();
		}
		return ids;
	}

	group('buildDailyQueue (BR-03)', () {
		test('lists due cards first, then new cards up to the remaining allowance', () async {
			// Arrange
			await context.setSettings(dailyNewLimit: 2);
			await context.cards.saveAll([
				reviewTestCard(id: 'due-late', dueAt: DateTime(2026, 12, 1, 9)),
				reviewTestCard(id: 'due-early', dueAt: DateTime(2026, 11, 29)),
				reviewTestCard(id: 'future', dueAt: DateTime(2026, 12, 5)),
				newTestCard(id: 'introduced'),
				newTestCard(id: 'new-1'),
				newTestCard(id: 'new-2'),
			]);
			// One new card was already introduced today, so one slot is left.
			await context.recorder.record(const CardId('introduced'), Rating.easy, ReviewSource.study);
			context.clock.current = now.add(const Duration(minutes: 1));

			// Act
			final queue = await context.studyService.buildDailyQueue();

			// Assert
			expect(queue.type, QueueType.daily);
			expect(idsOf(queue), ['due-early', 'due-late', 'new-1']);
		});

		test('adds no new cards once the daily limit is used up', () async {
			// Arrange
			await context.setSettings(dailyNewLimit: 0);
			await context.cards.saveAll([newTestCard(id: 'new-1')]);

			// Act
			final queue = await context.studyService.buildDailyQueue();

			// Assert
			expect(queue.isCompleted, isTrue);
		});

		test('limits the queue to one deck when requested', () async {
			// Arrange
			await context.cards.saveAll([
				reviewTestCard(id: 'mine', dueAt: DateTime(2026, 11, 30)),
				reviewTestCard(id: 'other', deckId: otherDeck, dueAt: DateTime(2026, 11, 30)),
			]);

			// Act
			final queue = await context.studyService.buildDailyQueue(deckId: testDeckId);

			// Assert
			expect(idsOf(queue), ['mine']);
		});
	});

	group('buildWeakQueue (BR-05)', () {
		test('contains only cards whose recent error rate reaches the threshold', () async {
			// Arrange
			await context.cards.saveAll([newTestCard(id: 'weak'), newTestCard(id: 'strong')]);
			for (var i = 0; i < 4; i++) {
				final at = DateTime(2026, 11, 20 + i);
				await context.logs.append(testLog('weak', i < 2 ? Rating.again : Rating.good, at));
				await context.logs.append(testLog('strong', Rating.good, at));
			}

			// Act
			final queue = await context.studyService.buildWeakQueue();

			// Assert
			expect(queue.type, QueueType.weak);
			expect(idsOf(queue), ['weak']);
		});

		test('returns an empty queue when there is no history', () async {
			// Arrange & Act
			final queue = await context.studyService.buildWeakQueue();

			// Assert
			expect(queue.isCompleted, isTrue);
		});
	});

	group('submitReview', () {
		test('records weak-queue answers as weak practice', () async {
			// Arrange
			await context.cards.save(reviewTestCard(id: 'a', dueAt: DateTime(2026, 12, 10)));

			// Act
			final result = await context.studyService.submitReview(const CardId('a'), Rating.good, QueueType.weak);

			// Assert
			expect(result.affectsSchedule, isFalse);
			final log = (await context.logs.findRecentHistories(null, 1)).single.logs.single;
			expect(log.source, ReviewSource.weakPractice);
		});
	});

	group('getCard', () {
		test('throws CardNotFoundException for an unknown id', () {
			// Arrange & Act & Assert
			expect(context.studyService.getCard(const CardId('missing')), throwsA(isA<CardNotFoundException>()));
		});
	});

	group('completeDailyQueue', () {
		test('raises DailyQueueCompleted when nothing is due today', () async {
			// Arrange
			final handler = RecordingHandler<DailyQueueCompleted>();
			context.eventBus.subscribe(handler);
			await context.cards.save(reviewTestCard(id: 'future', dueAt: DateTime(2026, 12, 5)));

			// Act
			final raised = await context.studyService.completeDailyQueue();

			// Assert
			expect(raised, isTrue);
			expect(handler.received.single.studyDay, StudyDay.of(now));
		});

		test('is a no-op while a card in any deck is still due', () async {
			// Arrange
			final handler = RecordingHandler<DailyQueueCompleted>();
			context.eventBus.subscribe(handler);
			await context.cards.save(reviewTestCard(id: 'due', deckId: otherDeck, dueAt: DateTime(2026, 11, 30)));

			// Act
			final raised = await context.studyService.completeDailyQueue();

			// Assert
			expect(raised, isFalse);
			expect(handler.received, isEmpty);
		});
	});
}
