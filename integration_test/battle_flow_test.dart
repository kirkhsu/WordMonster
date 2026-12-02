import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:word_monster/app/app.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/encrypted_database.dart';
import 'package:word_monster/infrastructure/security/database_key_provider.dart';
import 'package:word_monster/presentation/battle/battle_cubit.dart';

import '../test/helpers/card_fixtures.dart';

import 'frame_capture.dart';

/// Battle, bestiary and progress on the real platform with the bundled
/// bestiary asset and the real FSRS algorithm.
///
/// Run: flutter test integration_test/battle_flow_test.dart -d linux
void main() {
	IntegrationTestWidgetsFlutterBinding.ensureInitialized();


	testWidgets('battle, capture, bestiary and progress', (tester) async {
		// Arrange: ten learned words in an encrypted database
		final workDir = await Directory.systemTemp.createTemp('word_monster_it_battle_');
		final key = await DatabaseKeyProvider(const FlutterSecureSecretStore()).obtainKey();
		await configureDependencies(
			executor: EncryptedDatabase.openFile(File('${workDir.path}/${EncryptedDatabase.fileName}'), key),
			appDataPath: workDir.path,
			tempPath: workDir.path,
		);
		addTearDown(() async {
			await resetDependencies();
			await workDir.delete(recursive: true);
		});
		final db = locator<AppDatabase>();
		await DriftDeckRepository(db).save(Deck.createUserDeck(id: testDeckId, name: 'GRE 精選'));
		await DriftCardRepository(db).saveAll(learnedWords(dueAt: DateTime.now().subtract(const Duration(days: 1))));

		await tester.pumpWidget(capturable(const WordMonsterApp()));
		await tester.pumpAndSettle();

		// Act: open the lobby and start a battle
		await tester.tap(find.text('戰鬥'));
		await checkpoint(tester, '11_lobby');
		await tester.tap(find.byKey(Key('lobby.${testDeckId.value}')));
		await checkpoint(tester, '12_battle_question');

		// Answer correctly until the battle ends
		var first = true;
		while (find.byKey(const Key('battle.prompt')).evaluate().isNotEmpty) {
			final cubit = BlocProvider.of<BattleCubit>(tester.element(find.byKey(const Key('battle.prompt'))));
			final question = (cubit.state as BattleAsking).question;
			final option = find.byKey(Key('battle.option.${question.correctIndex}'));
			await tester.scrollUntilVisible(option, 100);
			await tester.ensureVisible(option);
			await tester.pumpAndSettle();
			await tester.tap(option);
			await tester.pumpAndSettle();
			if (first) {
				await checkpoint(tester, '13_battle_feedback');
				first = false;
			}
			await tester.scrollUntilVisible(find.byKey(const Key('battle.next')), 100);
			await tester.ensureVisible(find.byKey(const Key('battle.next')));
			await tester.pumpAndSettle();
			await tester.tap(find.byKey(const Key('battle.next')));
			await tester.pumpAndSettle();
		}
		expect(find.text('勝利！'), findsOneWidget);
		await checkpoint(tester, '14_battle_won');

		// Bestiary and progress
		await tester.tap(find.text('離開'));
		await tester.pumpAndSettle();
		await tester.tap(find.text('圖鑑'));
		await checkpoint(tester, '15_bestiary');
		expect(find.textContaining('已收服 1 / 9'), findsOneWidget);
		await tester.tap(find.text('進度'));
		await checkpoint(tester, '16_progress');
		await tester.scrollUntilVisible(find.byKey(const Key('progress.history')), 300);
		await checkpoint(tester, '17_progress_charts');

		// FR-10: a month of bars, then back to the week for the dark-mode shot.
		await tester.scrollUntilVisible(find.byKey(const Key('progress.range.month')), -300);
		await tester.tap(find.byKey(const Key('progress.range.month')));
		await tester.pumpAndSettle();
		expect(find.text('近 30 天作答', skipOffstage: false), findsOneWidget);
		await tester.scrollUntilVisible(find.byKey(const Key('progress.history')), 300);
		await checkpoint(tester, '17b_progress_month');

		// Dark mode uses its own validated chart steps (ChartColors).
		tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
		addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
		await tester.scrollUntilVisible(find.byKey(const Key('progress.mastery')), -300);
		await checkpoint(tester, '18_progress_dark');
	});
}
