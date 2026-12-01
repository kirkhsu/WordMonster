/// Immutable hit points. Invariant: 0 <= current <= max, max >= 1.
final class HitPoints {
	HitPoints({required this.current, required this.max}) {
		if (max < 1 || current < 0 || current > max) {
			throw ArgumentError('HitPoints must satisfy 0 <= current <= max and max >= 1');
		}
	}

	factory HitPoints.full(int max) => HitPoints(current: max, max: max);

	final int current;
	final int max;

	bool get isDepleted => current == 0;

	/// Never drops below zero.
	HitPoints damage(int amount) {
		if (amount < 0) {
			throw ArgumentError.value(amount, 'amount', 'must not be negative');
		}
		return HitPoints(current: current - amount < 0 ? 0 : current - amount, max: max);
	}

	@override
	bool operator ==(Object other) => other is HitPoints && other.current == current && other.max == max;

	@override
	int get hashCode => Object.hash(current, max);
}

/// Tunable battle parameters (Q-I defaults).
final class BattleRules {
	const BattleRules({
		required this.questionCount,
		required this.learnerMaxHp,
		required this.damagePerCorrect,
		required this.damagePerWrong,
	})  : assert(questionCount >= 1),
			assert(learnerMaxHp >= 1),
			assert(damagePerCorrect >= 1),
			assert(damagePerWrong >= 1);

	/// 10 questions, 3 hearts, 1 damage per answer (OOD 2.5).
	static const BattleRules defaults = BattleRules(
		questionCount: 10,
		learnerMaxHp: 3,
		damagePerCorrect: 1,
		damagePerWrong: 1,
	);

	/// BR-12: a battle needs at least this many learned cards.
	static const int minLearnedCards = 4;

	final int questionCount;
	final int learnerMaxHp;
	final int damagePerCorrect;
	final int damagePerWrong;
}
