import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Minimal secret storage port, so key handling is testable without the
/// platform Keychain / Keystore.
abstract interface class SecretStore {
	Future<String?> read(String key);
	Future<void> write(String key, String value);
}

/// [SecretStore] backed by iOS Keychain / Android Keystore (NFR-04).
final class FlutterSecureSecretStore implements SecretStore {
	const FlutterSecureSecretStore([this._storage = const FlutterSecureStorage()]);

	final FlutterSecureStorage _storage;

	@override
	Future<String?> read(String key) => _storage.read(key: key);

	@override
	Future<void> write(String key, String value) => _storage.write(key: key, value: value);
}

/// Provides the database encryption key: 256 random bits from a CSPRNG,
/// generated on first launch and kept only in secure storage.
///
/// The key must never be logged. Call [obtainKey] once at startup; concurrent
/// first-launch calls could otherwise generate two different keys.
final class DatabaseKeyProvider {
	DatabaseKeyProvider(this._store, {Random? random}) : _random = random ?? Random.secure();

	static const String storageKey = 'word_monster.db_key.v1';
	static const int keyLengthBytes = 32;
	static final RegExp _keyPattern = RegExp(r'^[0-9a-f]{64}$');

	final SecretStore _store;
	final Random _random;

	/// Hex keys only, which also makes it safe to embed in a PRAGMA statement.
	static bool isValidKey(String key) => _keyPattern.hasMatch(key);

	/// Returns the stored key, creating and storing one on first launch.
	///
	/// Throws [StateError] if the stored value is malformed (never silently
	/// replaced, because a new key would make the existing database unreadable).
	Future<String> obtainKey() async {
		final existing = await _store.read(storageKey);
		if (existing != null) {
			if (!isValidKey(existing)) {
				throw StateError('Stored database key is malformed');
			}
			return existing;
		}
		final key = _generateKey();
		await _store.write(storageKey, key);
		return key;
	}

	String _generateKey() {
		final buffer = StringBuffer();
		for (var i = 0; i < keyLengthBytes; i++) {
			buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
		}
		return buffer.toString();
	}
}
