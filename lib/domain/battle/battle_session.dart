import '../monster/monster_species.dart';
import '../shared/aggregate_root.dart';
import '../shared/domain_exception.dart';
import '../shared/ids.dart';
import '../shared/study_day.dart';
import 'battle_finished.dart';
import 'battle_question.dart';
import 'battle_rules.dart';

extension type const BattleSessionId(String value) {}

enum BattleStatus {
	inProgress,
	won,
	lost,
	escaped,
}

/// Result of one answer, for the battle screen.
final class AnswerOutcome {
	const AnswerOutcome({
		required this.cardId,
		required this.isCorrect,
		required this.correctIndex,
		required this.learnerHp,
		required this.enemyHp,
		required this.status,
	});

	final CardId cardId;
	final bool isCorrect;
	final int correctIndex;
	final HitPoints learnerHp;
	final HitPoints enemyHp;
	final BattleStatus status;
}

/// Aggregate root: one monster battle (E-06, BR-09). Lives in memory only;
/// every answer is persisted immediately as a ReviewLog by the application.
final class BattleSession extends AggregateRoot {
	/// Use BattleSessionFactory, which enforces BR-12. The enemy's hp is capped
	/// at the number of questions so a perfect run can always win.
	BattleSession.start({
		required this.id,
		required this.deckId,
		required this.enemy,
		required List<BattleQuestion> questions,
		required this.rules,
	})  : _questions = List<BattleQuestion>.unmodifiable(questions),
			_learnerHp = HitPoints.full(rules.learnerMaxHp),
			_enemyHp = HitPoints.full(enemy.baseHp < questions.length ? enemy.baseHp : questions.length) {
		if (questions.isEmpty) {
			throw ArgumentError('A battle needs at least one question');
		}
	}

	final BattleSessionId id;
	final DeckId deckId;
	final MonsterSpecies enemy;
	final BattleRules rules;
	final List<BattleQuestion> _questions;
	HitPoints _learnerHp;
	HitPoints _enemyHp;
	int _currentIndex = 0;
	BattleStatus _status = BattleStatus.inProgress;

	List<BattleQuestion> get questions => _questions;
	HitPoints get learnerHp => _learnerHp;
	HitPoints get enemyHp => _enemyHp;
	BattleStatus get status => _status;
	bool get isFinished => _status != BattleStatus.inProgress;
	int get questionNumber => _currentIndex + 1;

	int get correctCount =>
		_questions.where((q) => q.isAnswered && q.answeredIndex == q.correctIndex).length;

	/// Throws [BattleNotInProgressException] once the battle is over.
	BattleQuestion get currentQuestion {
		_ensureInProgress();
		return _questions[_currentIndex];
	}

	/// Applies an answer (BR-09): a correct answer damages the enemy, a wrong
	/// one damages the learner. Raises [BattleFinished] when the battle ends.
	AnswerOutcome answer(int selectedIndex, DateTime now) {
		final question = currentQuestion;
		final correct = question.answer(selectedIndex);
		if (correct) {
			_enemyHp = _enemyHp.damage(rules.damagePerCorrect);
		} else {
			_learnerHp = _learnerHp.damage(rules.damagePerWrong);
		}
		_currentIndex++;
		_resolve(now);
		return AnswerOutcome(
			cardId: question.cardId,
			isCorrect: correct,
			correctIndex: question.correctIndex,
			learnerHp: _learnerHp,
			enemyHp: _enemyHp,
			status: _status,
		);
	}

	void _resolve(DateTime now) {
		if (_enemyHp.isDepleted) {
			_status = BattleStatus.won;
		} else if (_learnerHp.isDepleted) {
			_status = BattleStatus.lost;
		} else if (_currentIndex >= _questions.length) {
			_status = BattleStatus.escaped;
		} else {
			return;
		}
		addEvent(BattleFinished(
			sessionId: id,
			result: _status,
			enemySpeciesId: enemy.id,
			correctCount: correctCount,
			questionCount: _currentIndex,
			studyDay: StudyDay.of(now),
			occurredAt: now,
		));
	}

	void _ensureInProgress() {
		if (isFinished) {
			throw BattleNotInProgressException('Battle ${id.value} is already ${_status.name}');
		}
	}
}
