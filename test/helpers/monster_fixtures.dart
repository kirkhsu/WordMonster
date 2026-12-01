import 'package:word_monster/domain/domain.dart';

MonsterSpecies testSpecies({String id = 'inkblot', Rarity rarity = Rarity.common, int baseHp = 5}) => MonsterSpecies(
	id: SpeciesId(id),
	name: id,
	rarity: rarity,
	baseHp: baseHp,
	attack: 1,
	spriteAsset: 'assets/monsters/sprites/$id.png',
);

/// One species per rarity.
List<MonsterSpecies> testCatalog() => [
	testSpecies(id: 'common_a'),
	testSpecies(id: 'common_b'),
	testSpecies(id: 'rare_a', rarity: Rarity.rare, baseHp: 6),
	testSpecies(id: 'epic_a', rarity: Rarity.epic, baseHp: 8),
];
