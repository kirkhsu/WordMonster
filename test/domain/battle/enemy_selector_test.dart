import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/monster_fixtures.dart';

void main() {
	Map<Rarity, int> draw(int level, {int times = 2000}) {
		final selector = EnemySelector(random: Random(7));
		final counts = <Rarity, int>{};
		for (var i = 0; i < times; i++) {
			final species = selector.select(testCatalog(), PlayerLevel(level));
			counts.update(species.rarity, (n) => n + 1, ifAbsent: () => 1);
		}
		return counts;
	}

	group('EnemySelector', () {
		test('offers only common monsters to beginners', () {
			// Arrange & Act
			final counts = draw(1);

			// Assert
			expect(counts.keys, [Rarity.common]);
		});

		test('unlocks rare at level 3 and epic at level 6, weighted 70/25/5', () {
			// Arrange & Act
			final level3 = draw(3);
			final level6 = draw(6, times: 10000);

			// Assert
			expect(level3.keys.toSet(), {Rarity.common, Rarity.rare});
			expect(level6.keys.toSet(), Rarity.values.toSet());
			expect(level6[Rarity.common]! / 10000, closeTo(0.70, 0.03));
			expect(level6[Rarity.rare]! / 10000, closeTo(0.25, 0.03));
			expect(level6[Rarity.epic]! / 10000, closeTo(0.05, 0.02));
		});

		test('throws when no species is available at the level', () {
			// Arrange
			final onlyEpic = [testSpecies(id: 'epic_only', rarity: Rarity.epic)];

			// Act & Assert
			expect(() => EnemySelector().select(onlyEpic, PlayerLevel(1)), throwsStateError);
			expect(() => EnemySelector().select(const [], PlayerLevel(10)), throwsStateError);
		});
	});
}
