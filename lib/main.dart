import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/di/service_locator.dart';
import 'application/deck/built_in_deck_provisioner.dart';
import 'infrastructure/persistence/encrypted_database.dart';
import 'infrastructure/security/database_key_provider.dart';

Future<void> main() async {
	WidgetsFlutterBinding.ensureInitialized();
	configureLogging();
	final supportDir = await getApplicationSupportDirectory();
	final tempDir = await getTemporaryDirectory();
	await configureDependencies(
		executor: EncryptedDatabase.openDefault(DatabaseKeyProvider(const FlutterSecureSecretStore())),
		appDataPath: supportDir.path,
		tempPath: tempDir.path,
	);
	await _provisionBuiltInDecks();
	runApp(const WordMonsterApp());
}

/// Installs or upgrades bundled decks (FR-15). A broken word list must not
/// keep the app from starting, so failures are logged only.
Future<void> _provisionBuiltInDecks() async {
	try {
		await locator<BuiltInDeckProvisioner>().ensureProvisioned();
	} catch (error, stackTrace) {
		Logger('main').severe('Built-in deck provisioning failed: ${error.runtimeType}', null, stackTrace);
	}
}

/// Routes `package:logging` records to the platform log / DevTools.
/// Release builds keep warnings and errors only.
void configureLogging() {
	Logger.root.level = kReleaseMode ? Level.WARNING : Level.INFO;
	Logger.root.onRecord.listen((record) {
		developer.log(
			record.message,
			time: record.time,
			level: record.level.value,
			name: record.loggerName,
			error: record.error,
			stackTrace: record.stackTrace,
		);
	});
}
