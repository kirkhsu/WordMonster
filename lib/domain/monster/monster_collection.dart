import '../shared/player_level.dart';
import 'monster_species.dart';

/// A collected monster (E-10). Its level is derived from [exp] with the same
/// curve as the learner, so it is never stored separately.
final class OwnedMonster {
	OwnedMonster({required this.speciesId, required int exp, required this.capturedAt}) : _exp = exp {
		if (exp < 0) {
			throw ArgumentError.value(exp, 'exp', 'must not be negative');
		}
	}

	final SpeciesId speciesId;
	final DateTime capturedAt;
	int _exp;

	int get exp => _exp;

	PlayerLevel get level => PlayerLevel.fromTotalExp(_exp);

	void gainExp(int amount) {
		if (amount < 0) {
			throw ArgumentError.value(amount, 'amount', 'must not be negative');
		}
		_exp += amount;
	}
}

/// Outcome of [MonsterCollection.collect].
final class CollectResult {
	const CollectResult({required this.isNewCapture, required this.monster});

	final bool isNewCapture;
	final OwnedMonster monster;
}

/// Aggregate root: the learner's collected monsters (E-09). At most one
/// [OwnedMonster] per species.
final class MonsterCollection {
	MonsterCollection([Iterable<OwnedMonster> owned = const []]) {
		for (final monster in owned) {
			if (_owned.containsKey(monster.speciesId)) {
				throw ArgumentError('Duplicate species ${monster.speciesId.value} in collection');
			}
			_owned[monster.speciesId] = monster;
		}
	}

	final Map<SpeciesId, OwnedMonster> _owned = <SpeciesId, OwnedMonster>{};

	/// Capture order (insertion order of the backing map).
	List<OwnedMonster> get ownedMonsters => List<OwnedMonster>.unmodifiable(_owned.values);

	bool owns(SpeciesId id) => _owned.containsKey(id);

	/// BR-08: a defeated species joins the collection; if it is already owned,
	/// that monster gains [expReward] instead.
	CollectResult collect(MonsterSpecies species, int expReward, DateTime now) {
		final existing = _owned[species.id];
		if (existing != null) {
			existing.gainExp(expReward);
			return CollectResult(isNewCapture: false, monster: existing);
		}
		final captured = OwnedMonster(speciesId: species.id, exp: 0, capturedAt: now);
		_owned[species.id] = captured;
		return CollectResult(isNewCapture: true, monster: captured);
	}
}
