import '../../domain/domain.dart';

/// BR-08: a won battle adds the enemy to the collection, or gives exp to the
/// already-owned monster. Runs inside the battle's transaction.
final class CollectOnBattleFinishedHandler implements EventHandler<BattleFinished> {
	CollectOnBattleFinishedHandler({
		required MonsterSpeciesRepository species,
		required MonsterCollectionRepository collection,
		ExpPolicy expPolicy = ExpPolicy.defaults,
	})  : _species = species,
			_collection = collection,
			_expPolicy = expPolicy;

	final MonsterSpeciesRepository _species;
	final MonsterCollectionRepository _collection;
	final ExpPolicy _expPolicy;

	@override
	Future<void> handle(BattleFinished event) async {
		if (event.result != BattleStatus.won) {
			return;
		}
		final species = await _species.findById(event.enemySpeciesId);
		if (species == null) {
			// Bestiary entries are never removed; a missing one means a
			// corrupted install, which must not cost the learner the battle.
			return;
		}
		final collection = await _collection.load();
		collection.collect(species, _expPolicy.monsterExpOnWin, event.occurredAt);
		await _collection.save(collection);
	}
}
