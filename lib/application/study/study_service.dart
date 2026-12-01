import 'dart:math' as math;

import '../../domain/domain.dart';
import 'review_recorder.dart';

/// Today's workload for the home screen.
final class TodayOverview {
	const TodayOverview({required this.dueCount, required this.newAvailable});

	final int dueCount;
	final int newAvailable;

	bool get hasWork => dueCount + newAvailable > 0;
}

/// Use cases for flashcard study: daily queue (BR-03), weak-word practice
/// (BR-05) and answer submission.
final class StudyService {
	StudyService({
		required CardRepository cards,
		required ReviewLogRepository logs,
		required LearnerRepository learner,
		required ReviewRecorder recorder,
		required UnitOfWork unitOfWork,
		required DomainEventBus eventBus,
		required Clock clock,
	})  : _cards = cards,
			_logs = logs,
			_learner = learner,
			_recorder = recorder,
			_unitOfWork = unitOfWork,
			_eventBus = eventBus,
			_clock = clock;

	/// Safety cap so a huge backlog cannot load an unbounded list into memory.
	static const int maxDueCardsPerQueue = 1000;

	final CardRepository _cards;
	final ReviewLogRepository _logs;
	final LearnerRepository _learner;
	final ReviewRecorder _recorder;
	final UnitOfWork _unitOfWork;
	final DomainEventBus _eventBus;
	final Clock _clock;

	/// Counts for the home screen: cards due today and new cards still
	/// available within today's allowance (BR-03).
	Future<TodayOverview> getTodayOverview({DeckId? deckId}) async {
		final day = StudyDay.of(_clock.now());
		final settings = (await _learner.load()).settings;
		final dueCount = await _cards.countDue(deckId, day.endsAt);
		final introducedToday = await _cards.countNewIntroducedOn(day);
		final newAllowance = math.max(0, settings.dailyNewLimit - introducedToday);
		final newAvailable = newAllowance == 0 ? 0 : (await _cards.findNew(deckId, newAllowance)).length;
		return TodayOverview(dueCount: dueCount, newAvailable: newAvailable);
	}

	/// Due cards first (earliest due first), then new cards up to the
	/// remaining daily new-card allowance (BR-03).
	Future<ReviewQueue> buildDailyQueue({DeckId? deckId}) async {
		final day = StudyDay.of(_clock.now());
		final settings = (await _learner.load()).settings;

		final due = await _cards.findDue(deckId, day.endsAt, maxDueCardsPerQueue);
		final introducedToday = await _cards.countNewIntroducedOn(day);
		final newAllowance = math.max(0, settings.dailyNewLimit - introducedToday);
		final fresh = newAllowance == 0 ? const <Card>[] : await _cards.findNew(deckId, newAllowance);

		return ReviewQueue(
			type: QueueType.daily,
			day: day,
			cardIds: [...due.map((card) => card.id), ...fresh.map((card) => card.id)],
		);
	}

	/// Cards whose recent error rate reaches the learner's threshold (BR-05).
	/// Returns an empty queue when there is no weak card.
	Future<ReviewQueue> buildWeakQueue({DeckId? deckId}) async {
		final day = StudyDay.of(_clock.now());
		final settings = (await _learner.load()).settings;
		final histories = await _logs.findRecentHistories(deckId, settings.weakWindowSize);
		final weak = WeakWordList.analyze(
			histories,
			windowSize: settings.weakWindowSize,
			threshold: settings.weakThreshold,
		);
		return ReviewQueue(type: QueueType.weak, day: day, cardIds: weak.cardIds);
	}

	/// Throws [CardNotFoundException] when [id] does not exist.
	Future<Card> getCard(CardId id) async {
		final card = await _cards.findById(id);
		if (card == null) {
			throw CardNotFoundException('Card ${id.value} not found');
		}
		return card;
	}

	/// Daily answers use the standard policy; weak-practice answers use the
	/// practice policy (BR-04).
	Future<ReviewResult> submitReview(CardId id, Rating rating, QueueType queueType) {
		final source = switch (queueType) {
			QueueType.daily => ReviewSource.study,
			QueueType.weak => ReviewSource.weakPractice,
		};
		return _recorder.record(id, rating, source);
	}

	/// Raises [DailyQueueCompleted] if no card in any deck is still due today.
	/// Returns whether the event was raised; calling it early is a harmless
	/// no-op (e.g. after finishing a single-deck queue while others are due).
	Future<bool> completeDailyQueue() {
		return _unitOfWork.run(() async {
			final now = _clock.now();
			final day = StudyDay.of(now);
			final remainingDue = await _cards.countDue(null, day.endsAt);
			if (remainingDue > 0) {
				return false;
			}
			await _eventBus.publishAll([DailyQueueCompleted(studyDay: day, occurredAt: now)]);
			return true;
		});
	}
}
