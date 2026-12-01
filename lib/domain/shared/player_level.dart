/// Level derived from accumulated experience. The same curve is used for the
/// learner and for collected monsters.
///
/// Reaching level L requires `50 × L × (L − 1)` total exp:
/// Lv2 = 100, Lv3 = 300, Lv4 = 600 (OOD 2.5).
final class PlayerLevel implements Comparable<PlayerLevel> {
	PlayerLevel(this.value) {
		if (value < 1 || value > maxLevel) {
			throw ArgumentError.value(value, 'value', 'must be within [1, $maxLevel]');
		}
	}

	factory PlayerLevel.fromTotalExp(int totalExp) {
		if (totalExp < 0) {
			throw ArgumentError.value(totalExp, 'totalExp', 'must not be negative');
		}
		var level = 1;
		while (level < maxLevel && expRequiredFor(level + 1) <= totalExp) {
			level++;
		}
		return PlayerLevel(level);
	}

	static const int maxLevel = 999;

	final int value;

	/// Total exp needed to reach [level].
	static int expRequiredFor(int level) {
		if (level < 1) {
			throw ArgumentError.value(level, 'level', 'must be at least 1');
		}
		return 50 * level * (level - 1);
	}

	@override
	int compareTo(PlayerLevel other) => value.compareTo(other.value);

	@override
	bool operator ==(Object other) => other is PlayerLevel && other.value == value;

	@override
	int get hashCode => value.hashCode;
}
