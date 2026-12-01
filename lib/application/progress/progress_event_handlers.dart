import '../../domain/domain.dart';

/// Updates activity, exp and streak for every answer (BR-06, BR-07).
final class ProgressOnCardReviewedHandler implements EventHandler<CardReviewed> {
	ProgressOnCardReviewedHandler(this._progress, {ExpPolicy expPolicy = ExpPolicy.defaults}) : _expPolicy = expPolicy;

	final LearnerProgressRepository _progress;
	final ExpPolicy _expPolicy;

	@override
	Future<void> handle(CardReviewed event) async {
		final progress = await _progress.load(event.studyDay);
		progress.recordReview(event, _expPolicy);
		await _progress.save(progress);
	}
}

/// Adds the battle bonus and counts the battle.
final class ProgressOnBattleFinishedHandler implements EventHandler<BattleFinished> {
	ProgressOnBattleFinishedHandler(this._progress, {ExpPolicy expPolicy = ExpPolicy.defaults}) : _expPolicy = expPolicy;

	final LearnerProgressRepository _progress;
	final ExpPolicy _expPolicy;

	@override
	Future<void> handle(BattleFinished event) async {
		final progress = await _progress.load(event.studyDay);
		progress.recordBattle(event, _expPolicy);
		await _progress.save(progress);
	}
}

/// Grants the daily-queue bonus once per study day (idempotent, Q-K).
final class ProgressOnDailyQueueCompletedHandler implements EventHandler<DailyQueueCompleted> {
	ProgressOnDailyQueueCompletedHandler(this._progress, {ExpPolicy expPolicy = ExpPolicy.defaults})
		: _expPolicy = expPolicy;

	final LearnerProgressRepository _progress;
	final ExpPolicy _expPolicy;

	@override
	Future<void> handle(DailyQueueCompleted event) async {
		final progress = await _progress.load(event.studyDay);
		if (progress.recordDailyQueueCompleted(event.studyDay, _expPolicy)) {
			await _progress.save(progress);
		}
	}
}
