import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/infrastructure/security/database_key_provider.dart';

final class InMemorySecretStore implements SecretStore {
	final Map<String, String> values = <String, String>{};

	@override
	Future<String?> read(String key) async => values[key];

	@override
	Future<void> write(String key, String value) async => values[key] = value;
}

void main() {
	group('DatabaseKeyProvider', () {
		test('generates and stores a 256-bit hex key on first launch', () async {
			// Arrange
			final store = InMemorySecretStore();
			final provider = DatabaseKeyProvider(store, random: Random(1));

			// Act
			final key = await provider.obtainKey();

			// Assert
			expect(DatabaseKeyProvider.isValidKey(key), isTrue);
			expect(store.values[DatabaseKeyProvider.storageKey], key);
		});

		test('returns the stored key on later launches', () async {
			// Arrange
			final store = InMemorySecretStore();
			final first = await DatabaseKeyProvider(store, random: Random(1)).obtainKey();

			// Act
			final second = await DatabaseKeyProvider(store, random: Random(2)).obtainKey();

			// Assert
			expect(second, first);
		});

		test('refuses to replace a malformed stored key', () async {
			// Arrange
			final store = InMemorySecretStore()..values[DatabaseKeyProvider.storageKey] = 'not-a-key';

			// Act & Assert
			expect(DatabaseKeyProvider(store).obtainKey(), throwsStateError);
			expect(store.values[DatabaseKeyProvider.storageKey], 'not-a-key');
		});
	});
}
