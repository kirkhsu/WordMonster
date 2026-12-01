import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

void main() {
	group('Deck', () {
		test('only built-in decks are read-only (BR-11)', () {
			// Arrange & Act
			final user = Deck.createUserDeck(id: const DeckId('u'), name: 'Mine');
			final imported = Deck.createImported(id: const DeckId('i'), name: 'GRE');
			final builtIn = Deck.createBuiltIn(id: const DeckId('b'), name: 'TOEIC', version: '2026.1');

			// Assert
			expect(user.isContentEditable, isTrue);
			expect(imported.isContentEditable, isTrue);
			expect(builtIn.isContentEditable, isFalse);
			expect(builtIn.builtInVersion, '2026.1');
		});

		test('trims names and rejects blank or overlong names', () {
			// Arrange
			final deck = Deck.createUserDeck(id: const DeckId('u'), name: '  Mine  ');

			// Act
			deck.rename(' Renamed ');

			// Assert
			expect(deck.name, 'Renamed');
			expect(() => deck.rename('  '), throwsA(isA<InvalidDeckNameException>()));
			expect(
				() => Deck.createUserDeck(id: const DeckId('x'), name: 'a' * (Deck.maxNameLength + 1)),
				throwsA(isA<InvalidDeckNameException>()),
			);
		});

		test('restore rejects a version on a non built-in deck and vice versa', () {
			// Arrange & Act & Assert
			expect(
				() => Deck.restore(id: const DeckId('x'), name: 'X', source: DeckSource.userCreated, builtInVersion: '1'),
				throwsArgumentError,
			);
			expect(
				() => Deck.restore(id: const DeckId('x'), name: 'X', source: DeckSource.builtIn, builtInVersion: null),
				throwsArgumentError,
			);
		});
	});
}
