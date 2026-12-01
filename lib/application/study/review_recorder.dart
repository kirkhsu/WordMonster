import '../../domain/domain.dart';

/// Result of recording one answer.
final class ReviewResult {
	const ReviewResult({
		required this.cardId,
		required this.affectsSchedule,
		required this.nextDueAt,
	});

	final CardId cardId;
	final bool affectsSchedule;

	/// New due time when the schedule changed; null otherwise.
	final DateTime? nextDueAt;
}

/// Single write path for every answer, regardless of source (Study,
/// WeakPractice, Battle), so BR-02 / NFR-03 are enforced in one place.
final class ReviewRecorder {
	ReviewRecorder({
		required CardRepository cards,
		required ReviewLogRepository logs,
		required LearnerRepository learner,
		required SchedulingAlgorithm algorithm,
		required UnitOfWork unitOfWork,
		required DomainEventBus eventBus,
		required Clock clock,
	})  : _cards = cards,
			_logs = logs,
			_learner = learner,
			_algorithm = algorithm,
			_unitOfWork = unitOfWork,
			_eventBus = eventBus,
			_clock = clock;

	final CardRepository _cards;
	final ReviewLogRepository _logs;
	final LearnerRepository _learner;
	final SchedulingAlgorithm _algorithm;
	final UnitOfWork _unitOfWork;
	final DomainEventBus _eventBus;
	final Clock _clock;

	/// Applies [rating] to the card and, in one transaction, saves the card,
	/// appends the ReviewLog and dispatches CardReviewed to its handlers.
	/// Any failure rolls everything back.
	///
	/// Throws [CardNotFoundException] when [id] does not exist.
	Future<ReviewResult> record(CardId id, Rating rating, ReviewSource source) {
		return _unitOfWork.run(() async {
			final card = await _cards.findById(id);
			if (card == null) {
				throw CardNotFoundException('Card ${id.value} not found');
			}
			final settings = (await _learner.load()).settings;
			final scheduler = Scheduler(_algorithm, settings.desiredRetention);

			final log = card.applyReview(
				rating: rating,
				source: source,
				now: _clock.now(),
				scheduler: scheduler,
			);

			await _cards.save(card);
			await _logs.append(log);
			await _eventBus.publishAll(card.pullDomainEvents());

			return ReviewResult(
				cardId: id,
				affectsSchedule: log.affectsSchedule,
				nextDueAt: log.affectsSchedule ? card.dueAt : null,
			);
		});
	}
}
