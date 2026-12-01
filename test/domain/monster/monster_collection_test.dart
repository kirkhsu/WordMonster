import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/monster_fixtures.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);

	group('MonsterCollection (BR-08)', () {
		test('captures a species the first time it is defeated', () {
			// Arrange
			final collection = MonsterCollection();

			// Act
			final result = collection.collect(testSpecies(id: 'inkblot'), 10, now);

			// Assert
			expect(result.isNewCapture, isTrue);
			expect(result.monster.exp, 0);
			expect(result.monster.capturedAt, now);
			expect(collection.owns(const SpeciesId('inkblot')), isTrue);
		});

		test('gives exp to an owned monster instead of capturing it again', () {
			// Arrange
			final collection = MonsterCollection()..collect(testSpecies(id: 'inkblot'), 10, now);

			// Act
			final result = collection.collect(testSpecies(id: 'inkblot'), 100, now.add(const Duration(days: 1)));

			// Assert
			expect(result.isNewCapture, isFalse);
			expect(result.monster.exp, 100);
			expect(result.monster.level, PlayerLevel(2));
			expect(result.monster.capturedAt, now);
			expect(collection.ownedMonsters, hasLength(1));
		});

		test('rejects duplicate species and negative exp', () {
			// Arrange
			final monster = OwnedMonster(speciesId: const SpeciesId('a'), exp: 0, capturedAt: now);

			// Act & Assert
			expect(() => MonsterCollection([monster, monster]), throwsArgumentError);
			expect(() => monster.gainExp(-1), throwsArgumentError);
		});
	});

	group('PlayerLevel', () {
		test('follows 50 x L x (L - 1) exp thresholds', () {
			// Arrange & Act & Assert
			expect(PlayerLevel.fromTotalExp(0).value, 1);
			expect(PlayerLevel.fromTotalExp(99).value, 1);
			expect(PlayerLevel.fromTotalExp(100).value, 2);
			expect(PlayerLevel.fromTotalExp(300).value, 3);
			expect(PlayerLevel.fromTotalExp(599).value, 3);
			expect(PlayerLevel.expRequiredFor(4), 600);
		});

		test('rejects negative exp and out-of-range levels', () {
			// Arrange & Act & Assert
			expect(() => PlayerLevel.fromTotalExp(-1), throwsArgumentError);
			expect(() => PlayerLevel(0), throwsArgumentError);
		});
	});

	group('MonsterSpecies', () {
		test('validates id, name and hp', () {
			// Arrange & Act & Assert
			expect(() => testSpecies(id: 'Bad Id'), throwsArgumentError);
			expect(() => testSpecies(baseHp: 0), throwsArgumentError);
			expect(() => testSpecies(baseHp: MonsterSpecies.maxBaseHp + 1), throwsArgumentError);
		});
	});
}
