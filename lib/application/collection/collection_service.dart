import '../../domain/domain.dart';

/// One bestiary entry for the collection screen.
final class BestiaryEntry {
	const BestiaryEntry({required this.species, required this.owned});

	final MonsterSpecies species;

	/// Null while the species has not been captured.
	final OwnedMonster? owned;
}

/// Read side of the monster collection (FR-11).
final class CollectionService {
	CollectionService({
		required MonsterSpeciesRepository species,
		required MonsterCollectionRepository collection,
	})  : _species = species,
			_collection = collection;

	final MonsterSpeciesRepository _species;
	final MonsterCollectionRepository _collection;

	/// Every species in bestiary order, with capture data when owned.
	Future<List<BestiaryEntry>> bestiary() async {
		final collection = await _collection.load();
		final owned = {for (final monster in collection.ownedMonsters) monster.speciesId: monster};
		return [
			for (final species in await _species.findAll()) BestiaryEntry(species: species, owned: owned[species.id]),
		];
	}
}
