import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/monster/asset_monster_species_repository.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_monster_collection_repository.dart';

import '../../helpers/monster_fixtures.dart';
import '../../helpers/test_doubles.dart';

void main() {
	group('AssetMonsterSpeciesRepository', () {
		test('the bundled bestiary is valid and offers every rarity', () async {
			// Arrange
			final repository = AssetMonsterSpeciesRepository(
				loadJson: () => File(AssetMonsterSpeciesRepository.assetPath).readAsString(),
			);

			// Act
			final species = await repository.findAll();

			// Assert
			expect(species, hasLength(9));
			expect(species.map((s) => s.rarity).toSet(), Rarity.values.toSet());
			expect((await repository.findById(const SpeciesId('inkblot')))!.name, '墨漬怪');
			expect(await repository.findById(const SpeciesId('missing')), isNull);
		});

		test('loads the asset only once', () async {
			// Arrange
			var loads = 0;
			final repository = AssetMonsterSpeciesRepository(loadJson: () async {
				loads++;
				return '{"species": [{"id": "a", "name": "A", "rarity": "common", "baseHp": 5, "attack": 1, "sprite": "a.png"}]}';
			});

			// Act
			await repository.findAll();
			await repository.findById(const SpeciesId('a'));

			// Assert
			expect(loads, 1);
		});

		test('rejects malformed, duplicate or empty bestiaries', () async {
			// Arrange
			const entry = '{"id": "a", "name": "A", "rarity": "common", "baseHp": 5, "attack": 1, "sprite": "a.png"}';

			// Act & Assert
			expect(() => AssetMonsterSpeciesRepository.parse('[]'), throwsFormatException);
			expect(() => AssetMonsterSpeciesRepository.parse('{"species": [{"id": "a", "rarity": "legendary"}]}'), throwsFormatException);
			expect(() => AssetMonsterSpeciesRepository.parse('{"species": [$entry, $entry]}'), throwsFormatException);
			await expectLater(
				AssetMonsterSpeciesRepository(loadJson: () async => '{"species": []}').findAll(),
				throwsFormatException,
			);
		});
	});

	group('DriftMonsterCollectionRepository', () {
		late AppDatabase db;

		setUp(() => db = newTestDatabase());
		tearDown(() => db.close());

		test('returns an empty collection, then round-trips captures and exp', () async {
			// Arrange
			final repository = DriftMonsterCollectionRepository(db);
			final capturedAt = DateTime(2026, 12, 1, 10, 0, 0, 123, 456);
			final collection = await repository.load();
			collection
				..collect(testSpecies(id: 'inkblot'), 10, capturedAt)
				..collect(testSpecies(id: 'inkblot'), 120, capturedAt)
				..collect(testSpecies(id: 'typo'), 10, capturedAt.add(const Duration(days: 1)));

			// Act
			await repository.save(collection);
			final loaded = await repository.load();

			// Assert
			expect(loaded.ownedMonsters.map((m) => m.speciesId.value), ['inkblot', 'typo']);
			expect(loaded.ownedMonsters.first.exp, 120);
			expect(loaded.ownedMonsters.first.level, PlayerLevel(2));
			expect(loaded.ownedMonsters.first.capturedAt, capturedAt);
		});
	});

	test('the empty repository starts with no monsters', () async {
		// Arrange
		final db = newTestDatabase();
		addTearDown(db.close);

		// Act
		final collection = await DriftMonsterCollectionRepository(db).load();

		// Assert
		expect(collection.ownedMonsters, isEmpty);
	});
}
