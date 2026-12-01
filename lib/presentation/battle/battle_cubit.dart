import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/battle/battle_service.dart';
import '../../application/collection/collection_service.dart';
import '../../domain/domain.dart';
import '../common/error_reporter.dart';

sealed class BattleViewState {
	const BattleViewState();
}

final class BattleLoading extends BattleViewState {
	const BattleLoading();
}

/// A question on screen. After an answer, [outcome] and [selectedIndex] are
/// set and the learner taps "next" to continue.
final class BattleAsking extends BattleViewState {
	const BattleAsking({
		required this.enemy,
		required this.question,
		required this.questionNumber,
		required this.questionCount,
		required this.learnerHp,
		required this.enemyHp,
		this.outcome,
		this.selectedIndex,
	});

	final MonsterSpecies enemy;
	final BattleQuestion question;
	final int questionNumber;
	final int questionCount;
	final HitPoints learnerHp;
	final HitPoints enemyHp;
	final AnswerOutcome? outcome;
	final int? selectedIndex;

	bool get isAnswered => outcome != null;
}

final class BattleOver extends BattleViewState {
	const BattleOver({
		required this.enemy,
		required this.result,
		required this.correctCount,
		required this.answeredCount,
		required this.newlyCaptured,
	});

	final MonsterSpecies enemy;
	final BattleStatus result;
	final int correctCount;
	final int answeredCount;

	/// True when this win added the enemy to the collection (BR-08);
	/// a win against an owned species gave it exp instead.
	final bool newlyCaptured;
}

final class BattleError extends BattleViewState {
	const BattleError(this.error);

	final Object error;
}

/// One monster battle (FR-07, US-03).
class BattleCubit extends Cubit<BattleViewState> {
	BattleCubit({required BattleService battle, required CollectionService collection, required this.deckId})
		: _battle = battle,
			_collection = collection,
			super(const BattleLoading());

	final BattleService _battle;
	final CollectionService _collection;
	final DeckId deckId;

	BattleSession? _session;
	bool _ownedEnemyBefore = false;
	bool _busy = false;

	Future<void> start() async {
		emit(const BattleLoading());
		try {
			final session = await _battle.startBattle(deckId);
			final bestiary = await _collection.bestiary();
			_ownedEnemyBefore = bestiary.any((e) => e.species.id == session.enemy.id && e.owned != null);
			_session = session;
			_emitQuestion(session);
		} catch (error, stackTrace) {
			reportError('BattleCubit.start', error, stackTrace);
			emit(BattleError(error));
		}
	}

	/// Ignored while an answer is being saved or already shown.
	Future<void> answer(int index) async {
		final current = state;
		final session = _session;
		if (current is! BattleAsking || current.isAnswered || session == null || _busy) {
			return;
		}
		_busy = true;
		try {
			final outcome = await _battle.answer(session.id, index);
			emit(BattleAsking(
				enemy: current.enemy,
				question: current.question,
				questionNumber: current.questionNumber,
				questionCount: current.questionCount,
				learnerHp: outcome.learnerHp,
				enemyHp: outcome.enemyHp,
				outcome: outcome,
				selectedIndex: index,
			));
		} catch (error, stackTrace) {
			reportError('BattleCubit.answer', error, stackTrace);
			emit(BattleError(error));
		} finally {
			_busy = false;
		}
	}

	void next() {
		final current = state;
		final session = _session;
		if (current is! BattleAsking || !current.isAnswered || session == null) {
			return;
		}
		if (current.outcome!.status == BattleStatus.inProgress) {
			_emitQuestion(session);
			return;
		}
		emit(BattleOver(
			enemy: session.enemy,
			result: session.status,
			correctCount: session.correctCount,
			answeredCount: session.questionNumber - 1,
			newlyCaptured: session.status == BattleStatus.won && !_ownedEnemyBefore,
		));
	}

	void _emitQuestion(BattleSession session) {
		emit(BattleAsking(
			enemy: session.enemy,
			question: session.currentQuestion,
			questionNumber: session.questionNumber,
			questionCount: session.questions.length,
			learnerHp: session.learnerHp,
			enemyHp: session.enemyHp,
		));
	}
}
