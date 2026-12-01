import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import 'app_database.dart';

/// Drift implementation of [MonsterCollectionRepository]. The collection is
/// small (one row per species), so it is loaded and saved as a whole.
final class DriftMonsterCollectionRepository implements MonsterCollectionRepository {
	DriftMonsterCollectionRepository(this._db);

	final AppDatabase _db;

	@override
	Future<MonsterCollection> load() async {
		final query = _db.select(_db.ownedMonsters)
			..orderBy([(t) => OrderingTerm.asc(t.capturedAt), (t) => OrderingTerm.asc(t.speciesId)]);
		final rows = await query.get();
		return MonsterCollection([
			for (final row in rows)
				OwnedMonster(speciesId: SpeciesId(row.speciesId), exp: row.exp, capturedAt: row.capturedAt),
		]);
	}

	@override
	Future<void> save(MonsterCollection collection) async {
		await _db.batch((batch) => batch.insertAllOnConflictUpdate(_db.ownedMonsters, [
			for (final monster in collection.ownedMonsters)
				OwnedMonstersCompanion(
					speciesId: Value(monster.speciesId.value),
					exp: Value(monster.exp),
					capturedAt: Value(monster.capturedAt),
				),
		]));
	}
}
