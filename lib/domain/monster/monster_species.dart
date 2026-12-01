extension type const SpeciesId(String value) {}

enum Rarity {
	common,
	rare,
	epic,
}

/// Read-only bestiary entry shipped with the app (E-08).
///
/// Invariants: id is `[a-z0-9_]`, name is non-blank, baseHp in [1, 20],
/// attack >= 0. [attack] is shown in the bestiary and reserved for future
/// balancing; battle damage currently comes from BattleRules.
final class MonsterSpecies {
	MonsterSpecies({
		required this.id,
		required this.name,
		required this.rarity,
		required this.baseHp,
		required this.attack,
		required this.spriteAsset,
	}) {
		if (!_idPattern.hasMatch(id.value)) {
			throw ArgumentError.value(id.value, 'id', 'must match ${_idPattern.pattern}');
		}
		if (name.trim().isEmpty) {
			throw ArgumentError.value(name, 'name', 'must not be blank');
		}
		if (baseHp < 1 || baseHp > maxBaseHp) {
			throw ArgumentError.value(baseHp, 'baseHp', 'must be within [1, $maxBaseHp]');
		}
		if (attack < 0) {
			throw ArgumentError.value(attack, 'attack', 'must not be negative');
		}
	}

	static const int maxBaseHp = 20;
	static final RegExp _idPattern = RegExp(r'^[a-z0-9_]{1,40}$');

	final SpeciesId id;
	final String name;
	final Rarity rarity;
	final int baseHp;
	final int attack;
	final String spriteAsset;
}
