import 'monster_collection.dart';
import 'monster_species.dart';

/// Read-only bestiary shipped with the app.
abstract interface class MonsterSpeciesRepository {
	Future<List<MonsterSpecies>> findAll();

	Future<MonsterSpecies?> findById(SpeciesId id);
}

abstract interface class MonsterCollectionRepository {
	/// Returns an empty collection when nothing was captured yet.
	Future<MonsterCollection> load();

	/// Upserts every owned monster. Call inside a UnitOfWork.
	Future<void> save(MonsterCollection collection);
}
