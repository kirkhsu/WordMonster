import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:word_monster/app/app.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/infrastructure/persistence/encrypted_database.dart';
import 'package:word_monster/infrastructure/security/database_key_provider.dart';
import 'package:word_monster/presentation/import/apkg_file_picker.dart';

import 'frame_capture.dart';

/// End-to-end run on a real device / desktop: real engine, real plugins
/// (libsecret / Keychain / Keystore, path_provider, sqlite3mc encryption).
/// Only the system file dialog is replaced by a fixed path.
///
/// Run: flutter test integration_test -d linux --dart-define=APKG_PATH=/abs/path/GRE.apkg
const String apkgPath = String.fromEnvironment('APKG_PATH');

final class _FixedPathPicker implements ApkgFilePicker {
	const _FixedPathPicker(this.path);

	final String path;

	@override
	Future<String?> pickApkg() async => path;
}

void main() {
	IntegrationTestWidgetsFlutterBinding.ensureInitialized();


	Future<void> pumpUntil(WidgetTester tester, Finder finder, {Duration timeout = const Duration(seconds: 60)}) async {
		final deadline = DateTime.now().add(timeout);
		while (finder.evaluate().isEmpty) {
			if (DateTime.now().isAfter(deadline)) {
				fail('Timed out waiting for $finder');
			}
			await Future<void>.delayed(const Duration(milliseconds: 200));
			await tester.pump();
		}
	}

	testWidgets('import a real deck and study it on an encrypted database', (tester) async {
		expect(apkgPath, isNotEmpty, reason: 'pass --dart-define=APKG_PATH=...');

		// Arrange: real secure storage key, encrypted database in a temp folder.
		final workDir = await Directory.systemTemp.createTemp('word_monster_it_');
		final dbFile = File('${workDir.path}/${EncryptedDatabase.fileName}');
		final key = await DatabaseKeyProvider(const FlutterSecureSecretStore()).obtainKey();
		await configureDependencies(
			executor: EncryptedDatabase.openFile(dbFile, key),
			appDataPath: workDir.path,
			tempPath: workDir.path,
			filePicker: const _FixedPathPicker(apkgPath),
		);
		addTearDown(() async {
			await resetDependencies();
			await workDir.delete(recursive: true);
		});

		await tester.pumpWidget(capturable(const WordMonsterApp()));
		await checkpoint(tester, '01_today_empty');

		// Act: import through the UI
		await tester.tap(find.text('卡組'));
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('decks.import')));
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('import.pick')));
		await pumpUntil(tester, find.byKey(const Key('import.summary')));
		await checkpoint(tester, '02_import_preview');

		final stopwatch = Stopwatch()..start();
		await tester.scrollUntilVisible(find.byKey(const Key('import.start')), 300, scrollable: find.byType(Scrollable).first);
		await tester.tap(find.byKey(const Key('import.start')));
		await pumpUntil(tester, find.byKey(const Key('import.report')), timeout: const Duration(minutes: 2));
		// ignore: avoid_print
		print('IMPORT_MS:${stopwatch.elapsedMilliseconds}');
		expect(find.text('單字或釋義空白，或內容過長：1 筆'), findsOneWidget);
		await checkpoint(tester, '03_import_report');

		await tester.tap(find.text('完成'));
		await checkpoint(tester, '04_decks');

		// Card browser on the imported deck: search, then the real audio player
		await tester.tap(find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('deck.menu.')));
		await tester.pumpAndSettle();
		await tester.tap(find.text('瀏覽卡片'));
		await tester.pumpAndSettle();
		await tester.enterText(find.byKey(const Key('cards.search')), 'aban');
		await tester.pumpAndSettle();
		expect(find.text('abandon'), findsOneWidget);
		await tester.tap(find.byKey(const Key('pronounce')).first);
		await tester.pumpAndSettle();
		await checkpoint(tester, '04b_card_browser');
		await tester.tap(find.byType(BackButton));
		await tester.pumpAndSettle();

		// Act: study a few cards from the home screen
		await tester.tap(find.text('今日'));
		await tester.pumpAndSettle();

		// Settings: Linux cannot schedule notifications, so the switch is
		// disabled; Android and iOS can.
		await tester.tap(find.byKey(const Key('today.settings')));
		await tester.pumpAndSettle();
		final reminderSwitch = tester.widget<SwitchListTile>(find.byKey(const Key('settings.reminder')));
		if (Platform.isLinux) {
			expect(find.text('這個平台不支援定時提醒'), findsOneWidget);
			expect(reminderSwitch.onChanged, isNull);
		} else {
			expect(find.text('這個平台不支援定時提醒'), findsNothing);
			expect(reminderSwitch.onChanged, isNotNull);
		}
		await checkpoint(tester, '04c_settings');
		await tester.tap(find.byType(BackButton));
		await checkpoint(tester, '05_today_with_cards');
		await tester.tap(find.byKey(const Key('today.startDaily')));
		await pumpUntil(tester, find.byKey(const Key('study.reveal')));
		await checkpoint(tester, '06_study_front');
		await tester.tap(find.byKey(const Key('study.reveal')));
		await checkpoint(tester, '07_study_revealed');
		for (var i = 0; i < 3; i++) {
			await tester.tap(find.byKey(const Key('study.rate.good')));
			await pumpUntil(tester, find.byKey(const Key('study.reveal')));
			await tester.tap(find.byKey(const Key('study.reveal')));
			await tester.pumpAndSettle();
		}
		// material_ui's BackButton is not the type tester.pageBack() looks for.
		await tester.tap(find.byType(BackButton));
		await checkpoint(tester, '08_today_after_study');

		// Assert: data landed in an encrypted file
		expect(find.text('3'), findsWidgets);
		final header = latin1.decode((await dbFile.openRead(0, 15).first).toList());
		expect(header, isNot('SQLite format 3'));
		// ignore: avoid_print
		print('DB_ENCRYPTED:${header != 'SQLite format 3'}');
	});
}
