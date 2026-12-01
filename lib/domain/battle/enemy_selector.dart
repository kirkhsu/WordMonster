import 'dart:math';

import '../monster/monster_species.dart';
import '../shared/player_level.dart';

/// Picks the enemy for a battle: rarer monsters unlock with the learner's
/// level, then a rarity is drawn by weight and a species uniformly within it.
final class EnemySelector {
	EnemySelector({Random? random}) : _random = random ?? Random();

	/// Level from which each rarity can appear.
	static const Map<Rarity, int> unlockLevel = {Rarity.common: 1, Rarity.rare: 3, Rarity.epic: 6};

	/// Relative draw weights among unlocked rarities.
	static const Map<Rarity, int> weight = {Rarity.common: 70, Rarity.rare: 25, Rarity.epic: 5};

	final Random _random;

	/// Throws [StateError] when the catalog has no species available at [level]
	/// (the bundled bestiary always contains common species).
	MonsterSpecies select(List<MonsterSpecies> catalog, PlayerLevel level) {
		final byRarity = <Rarity, List<MonsterSpecies>>{};
		for (final species in catalog) {
			if (level.value >= unlockLevel[species.rarity]!) {
				byRarity.putIfAbsent(species.rarity, () => <MonsterSpecies>[]).add(species);
			}
		}
		if (byRarity.isEmpty) {
			throw StateError('No monster species available for level ${level.value}');
		}

		final rarities = byRarity.keys.toList()..sort((a, b) => a.index.compareTo(b.index));
		final totalWeight = rarities.fold<int>(0, (sum, rarity) => sum + weight[rarity]!);
		var roll = _random.nextInt(totalWeight);
		var chosen = rarities.first;
		for (final rarity in rarities) {
			roll -= weight[rarity]!;
			if (roll < 0) {
				chosen = rarity;
				break;
			}
		}
		final candidates = byRarity[chosen]!;
		return candidates[_random.nextInt(candidates.length)];
	}
}
