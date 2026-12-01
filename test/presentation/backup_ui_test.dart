import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:word_monster/app/app.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';

import '../helpers/card_fixtures.dart';
import 'app_harness.dart';

void main() {
	Future<void> openSettings(WidgetTester tester) async {
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('today.settings')));
		await tester.pumpAndSettle();
	}

	Future<void> tapWithRealIo(WidgetTester tester, Finder finder) async {
		await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
		await tester.ensureVisible(finder);
		await tester.pumpAndSettle();
		await tester.tap(finder);
		await tester.pump();
		// Real file and database I/O only progresses while real time passes;
		// wait until the busy indicator (an endless animation) is gone.
		for (var i = 0; i < 100 && find.text('處理中…').evaluate().isNotEmpty; i++) {
			await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
			await tester.pump();
		}
		await tester.pumpAndSettle();
	}

	testWidgets('export a backup, change data, then restore it after confirmation', (tester) async {
		// Arrange
		final files = FakeBackupFileGateway();
		final workDir = await setUpApp(backupFiles: files);
		await seedDeck([newTestCard(id: 'a', headword: 'abandon')]);
		files.exportPath = '${workDir.path}/test.wmbackup';
		await openSettings(tester);

		// Act: export
		await tapWithRealIo(tester, find.byKey(const Key('backup.export')));

		// Assert
		expect(find.text('已匯出 1 個卡組、1 張卡片'), findsOneWidget);
		expect(File(files.exportPath!).existsSync(), isTrue);
		expect(files.delivered, [files.exportPath]);
		// Let the confirmation snack bar time out; it covers the restore button.
		await tester.pump(const Duration(seconds: 5));
		await tester.pumpAndSettle();

		// Arrange: change the data after the backup
		final cards = DriftCardRepository(locator<AppDatabase>());
		await tester.runAsync(() => cards.save(newTestCard(id: 'later', headword: 'zeal')));
		files.restorePath = files.exportPath;

		// Act: restore, confirming the destructive warning
		await tapWithRealIo(tester, find.byKey(const Key('backup.restore')));
		expect(find.text('從備份還原？'), findsOneWidget);
		await tapWithRealIo(tester, find.byKey(const Key('backup.confirmRestore')));

		// Assert
		expect(find.text('已還原 1 個卡組、1 張卡片'), findsOneWidget);
		expect(await tester.runAsync(() => cards.findById(const CardId('later'))), isNull);
		expect(await tester.runAsync(() => cards.findById(const CardId('a'))), isNotNull);
	});

	testWidgets('an invalid backup file shows a friendly error', (tester) async {
		// Arrange
		final files = FakeBackupFileGateway();
		final workDir = await setUpApp(backupFiles: files);
		files.restorePath = (File('${workDir.path}/fake.wmbackup')..writeAsStringSync('nope')).path;
		await openSettings(tester);

		// Act
		await tapWithRealIo(tester, find.byKey(const Key('backup.restore')));
		await tapWithRealIo(tester, find.byKey(const Key('backup.confirmRestore')));

		// Assert
		expect(find.text('這不是有效的 WordMonster 備份檔。'), findsOneWidget);
	});
}
