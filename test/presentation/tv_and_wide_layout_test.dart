import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:word_monster/app/app.dart';
import 'package:word_monster/presentation/battle/battle_cubit.dart';

import '../helpers/card_fixtures.dart';
import 'app_harness.dart';

void main() {
	Future<void> setTvViewport(WidgetTester tester) async {
		tester.view.physicalSize = const Size(1280, 720);
		tester.view.devicePixelRatio = 1.0;
		addTearDown(tester.view.reset);
	}

	testWidgets('wide / Android TV viewport uses NavigationRail and navigates all tabs cleanly', (tester) async {
		await setTvViewport(tester);
		await setUpApp();
		await seedDeck(learnedWords());

		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();

		expect(find.byKey(const Key('home.rail')), findsOneWidget);
		expect(find.byType(NavigationBar), findsNothing);
		expect(find.text('今日學習'), findsOneWidget);

		for (final tab in ['卡組', '戰鬥', '圖鑑', '進度', '今日']) {
			await tester.tap(find.descendant(of: find.byKey(const Key('home.rail')), matching: find.text(tab)));
			await tester.pumpAndSettle();
			expect(tester.takeException(), isNull);
		}
	});

	testWidgets('study screen supports TV remote select to reveal and digit shortcuts to rate', (tester) async {
		await setTvViewport(tester);
		await setUpApp();
		await seedDeck([newTestCard(id: 'a', headword: 'zeal')]);

		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();

		await tester.tap(find.byKey(const Key('today.startDaily')));
		await tester.pumpAndSettle();
		expect(find.byKey(const Key('study.meaning')), findsNothing);

		// Press TV remote Select / OK to reveal answer
		await tester.sendKeyEvent(LogicalKeyboardKey.select);
		await tester.pumpAndSettle();
		expect(find.byKey(const Key('study.meaning')), findsOneWidget);

		// Press 3 (Good) to rate and complete session
		await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
		await tester.pumpAndSettle();
		expect(find.text('本次作答 1 張，答對 1 張'), findsOneWidget);
	});

	testWidgets('battle screen renders 16:9 two-column arena and responds to keyboard/remote shortcuts', (tester) async {
		await setTvViewport(tester);
		await setUpApp();
		await seedDeck(learnedWords());

		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();

		await tester.tap(find.descendant(of: find.byKey(const Key('home.rail')), matching: find.text('戰鬥')));
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(Key('lobby.${testDeckId.value}')));
		await tester.pumpAndSettle();

		// Both enemy HP bar and option 3 are visible side-by-side without scrolling on 16:9
		final enemyRect = tester.getRect(find.byKey(const Key('battle.enemyHp')));
		final promptRect = tester.getRect(find.byKey(const Key('battle.prompt')));
		expect(enemyRect.right, lessThan(promptRect.left));

		// Answer via digit shortcut, then advance with remote Select
		final cubit = BlocProvider.of<BattleCubit>(tester.element(find.byKey(const Key('battle.prompt'))));
		final correct = (cubit.state as BattleAsking).question.correctIndex;
		const digits = [
			LogicalKeyboardKey.digit1,
			LogicalKeyboardKey.digit2,
			LogicalKeyboardKey.digit3,
			LogicalKeyboardKey.digit4,
		];
		await tester.sendKeyEvent(digits[correct]);
		await tester.pumpAndSettle();
		expect(find.byKey(const Key('battle.feedback')), findsOneWidget);

		await tester.sendKeyEvent(LogicalKeyboardKey.select);
		await tester.pumpAndSettle();
		expect(find.text('第 2 / 10 題'), findsOneWidget);
	});
}
