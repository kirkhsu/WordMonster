import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../domain/domain.dart';

/// Bestiary loaded once from the bundled `assets/monsters/species.json`.
final class AssetMonsterSpeciesRepository implements MonsterSpeciesRepository {
	/// [loadJson] is injectable so tests can run without the asset bundle.
	AssetMonsterSpeciesRepository({Future<String> Function()? loadJson})
		: _loadJson = loadJson ?? (() => rootBundle.loadString(assetPath));

	static const String assetPath = 'assets/monsters/species.json';

	final Future<String> Function() _loadJson;
	Future<List<MonsterSpecies>>? _catalog;

	@override
	Future<List<MonsterSpecies>> findAll() => _catalog ??= _load();

	@override
	Future<MonsterSpecies?> findById(SpeciesId id) async {
		for (final species in await findAll()) {
			if (species.id == id) {
				return species;
			}
		}
		return null;
	}

	Future<List<MonsterSpecies>> _load() async {
		final species = parse(await _loadJson());
		if (species.isEmpty) {
			throw const FormatException('Bestiary is empty');
		}
		return List<MonsterSpecies>.unmodifiable(species);
	}

	/// Throws [FormatException] for malformed data; species invariants are
	/// enforced by [MonsterSpecies] (ArgumentError).
	static List<MonsterSpecies> parse(String json) {
		final decoded = jsonDecode(json);
		final list = decoded is Map<String, dynamic> ? decoded['species'] : null;
		if (list is! List<dynamic>) {
			throw const FormatException('Bestiary must contain a "species" list');
		}
		final seen = <String>{};
		return [
			for (final entry in list)
				if (entry is Map<String, dynamic>) _parseSpecies(entry, seen) else throw const FormatException('Invalid species entry'),
		];
	}

	static MonsterSpecies _parseSpecies(Map<String, dynamic> entry, Set<String> seen) {
		final id = entry['id'];
		final name = entry['name'];
		final rarity = Rarity.values.asNameMap()[entry['rarity']];
		final baseHp = entry['baseHp'];
		final attack = entry['attack'];
		final sprite = entry['sprite'];
		if (id is! String || name is! String || rarity == null || baseHp is! int || attack is! int || sprite is! String) {
			throw FormatException('Invalid species entry: $id');
		}
		if (!seen.add(id)) {
			throw FormatException('Duplicate species id: $id');
		}
		return MonsterSpecies(
			id: SpeciesId(id),
			name: name,
			rarity: rarity,
			baseHp: baseHp,
			attack: attack,
			spriteAsset: sprite,
		);
	}
}
