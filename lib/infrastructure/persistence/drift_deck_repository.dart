import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import 'app_database.dart';

/// Drift implementation of [DeckRepository].
final class DriftDeckRepository implements DeckRepository {
	DriftDeckRepository(this._db);

	final AppDatabase _db;

	@override
	Future<Deck?> findById(DeckId id) async {
		final row = await (_db.select(_db.decks)..where((t) => t.id.equals(id.value))).getSingleOrNull();
		return row == null ? null : _toDomain(row);
	}

	@override
	Future<List<Deck>> findAll() async {
		final query = _db.select(_db.decks)
			..orderBy([(_) => OrderingTerm.asc(const CustomExpression<int>('rowid'))]);
		return (await query.get()).map(_toDomain).toList();
	}

	@override
	Future<void> save(Deck deck) async {
		// ON CONFLICT DO UPDATE (not REPLACE), so existing cards are never cascaded away.
		await _db.into(_db.decks).insertOnConflictUpdate(
			DecksCompanion(
				id: Value(deck.id.value),
				name: Value(deck.name),
				source: Value(deck.source),
				builtInVersion: Value(deck.builtInVersion),
			),
		);
	}

	@override
	Future<void> deleteCascade(DeckId id) async {
		await (_db.delete(_db.decks)..where((t) => t.id.equals(id.value))).go();
	}

	static Deck _toDomain(DeckRow row) => Deck.restore(
		id: DeckId(row.id),
		name: row.name,
		source: row.source,
		builtInVersion: row.builtInVersion,
	);
}
