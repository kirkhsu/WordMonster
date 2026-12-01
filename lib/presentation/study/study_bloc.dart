import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/study/study_service.dart';
import '../../domain/domain.dart';
import '../common/error_reporter.dart';

sealed class StudyEvent {
	const StudyEvent();
}

final class StudyStarted extends StudyEvent {
	const StudyStarted();
}

final class AnswerRevealed extends StudyEvent {
	const AnswerRevealed();
}

final class CardRated extends StudyEvent {
	const CardRated(this.rating);

	final Rating rating;
}

sealed class StudyState {
	const StudyState();
}

final class StudyLoading extends StudyState {
	const StudyLoading();
}

final class StudyInProgress extends StudyState {
	const StudyInProgress({required this.card, required this.revealed, required this.remaining});

	final Card card;
	final bool revealed;
	final int remaining;
}

final class StudyCompleted extends StudyState {
	const StudyCompleted({required this.reviewed, required this.correct, required this.dailyQueueFinished});

	final int reviewed;
	final int correct;

	/// True when this session finished today's daily queue (bonus granted).
	final bool dailyQueueFinished;
}

final class StudyFailure extends StudyState {
	const StudyFailure(this.error);

	final Object error;
}

/// Flashcard session (FR-03, FR-05, FR-06): front -> reveal -> rate -> next.
class StudyBloc extends Bloc<StudyEvent, StudyState> {
	StudyBloc({required StudyService study, required this.queueType, this.deckId})
		: _study = study,
			super(const StudyLoading()) {
		on<StudyStarted>(_onStarted);
		on<AnswerRevealed>(_onRevealed);
		on<CardRated>(_onRated);
	}

	final StudyService _study;
	final QueueType queueType;
	final DeckId? deckId;

	ReviewQueue? _queue;
	bool _submitting = false;
	int _reviewed = 0;
	int _correct = 0;

	Future<void> _onStarted(StudyStarted event, Emitter<StudyState> emit) async {
		emit(const StudyLoading());
		try {
			_queue = queueType == QueueType.daily
				? await _study.buildDailyQueue(deckId: deckId)
				: await _study.buildWeakQueue(deckId: deckId);
			await _showNext(emit);
		} catch (error, stackTrace) {
			reportError('StudyBloc._onStarted', error, stackTrace);
			emit(StudyFailure(error));
		}
	}

	void _onRevealed(AnswerRevealed event, Emitter<StudyState> emit) {
		final current = state;
		if (current is StudyInProgress && !current.revealed) {
			emit(StudyInProgress(card: current.card, revealed: true, remaining: current.remaining));
		}
	}

	Future<void> _onRated(CardRated event, Emitter<StudyState> emit) async {
		final current = state;
		final queue = _queue;
		// Ignore taps before the answer is shown and repeated taps while saving.
		if (current is! StudyInProgress || !current.revealed || queue == null || _submitting) {
			return;
		}
		_submitting = true;
		try {
			final result = await _study.submitReview(current.card.id, event.rating, queueType);
			queue.onReviewed(current.card.id, result.nextDueAt);
			_reviewed++;
			if (event.rating.isCorrect) {
				_correct++;
			}
			await _showNext(emit);
		} catch (error, stackTrace) {
			reportError('StudyBloc._onRated', error, stackTrace);
			emit(StudyFailure(error));
		} finally {
			_submitting = false;
		}
	}

	Future<void> _showNext(Emitter<StudyState> emit) async {
		final queue = _queue!;
		final nextId = queue.nextCardId();
		if (nextId == null) {
			final finishedDaily = queueType == QueueType.daily && _reviewed > 0 && await _study.completeDailyQueue();
			emit(StudyCompleted(reviewed: _reviewed, correct: _correct, dailyQueueFinished: finishedDaily));
			return;
		}
		final card = await _study.getCard(nextId);
		emit(StudyInProgress(card: card, revealed: false, remaining: queue.remaining));
	}
}
