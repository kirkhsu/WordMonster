import 'package:material_ui/material_ui.dart' hide Card;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/app/app.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/application/study/study_service.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/presentation/battle/battle_cubit.dart';
import 'package:word_monster/presentation/monster/monster_avatar.dart';

import '../helpers/card_fixtures.dart';
import '../helpers/monster_fixtures.dart';
import 'app_harness.dart';

void main() {
	Future<void> openTab(WidgetTester tester, String label) async {
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();
		await tester.tap(find.text(label));
		await tester.pumpAndSettle();
	}

	BattleAsking asking(WidgetTester tester) {
		final BuildContext context = tester.element(find.byKey(const Key('battle.prompt')));
		return BlocProvider.of<BattleCubit>(context).state as BattleAsking;
	}

	/// Brings [finder] fully on screen in the 800x600 test viewport.
	/// scrollUntilVisible only scrolls until the widget is *built* (lists build
	/// a cache area off screen); ensureVisible then scrolls it into view.
	Future<void> bringIntoView(WidgetTester tester, Finder finder) async {
		await tester.scrollUntilVisible(finder, 100);
		await tester.ensureVisible(finder);
		await tester.pumpAndSettle();
	}

	Future<void> tapOption(WidgetTester tester, int index) async {
		final option = find.byKey(Key('battle.option.$index'));
		await bringIntoView(tester, option);
		await tester.tap(option);
	}

	Future<void> answer(WidgetTester tester, {required bool correctly}) async {
		final question = asking(tester).question;
		final index = correctly ? question.correctIndex : (question.correctIndex + 1) % 4;
		await tapOption(tester, index);
		await tester.pumpAndSettle();
		await bringIntoView(tester, find.byKey(const Key('battle.next')));
		await tester.tap(find.byKey(const Key('battle.next')));
		await tester.pumpAndSettle();
	}

	testWidgets('lobby locks decks with fewer than four learned cards', (tester) async {
		// Arrange
		await setUpApp();
		await seedDeck(learnedWords().take(3).toList());

		// Act
		await openTab(tester, '戰鬥');

		// Assert
		expect(find.text('至少需要 4 張已學過的卡片（目前 3 張）'), findsOneWidget);
	});

	testWidgets('winning a battle captures the monster and fills the bestiary', (tester) async {
		// Arrange: one common species with 5 hp, ten learned words
		await setUpApp();
		await seedDeck(learnedWords());
		await openTab(tester, '圖鑑');
		expect(find.text('已收服 0 / 1'), findsOneWidget);
		expect(find.text('？？？'), findsOneWidget);
		await tester.tap(find.text('戰鬥'));
		await tester.pumpAndSettle();
		expect(find.text('已學過 10 張，可以出戰'), findsOneWidget);

		// Act
		await tester.tap(find.byKey(Key('lobby.${testDeckId.value}')));
		await tester.pumpAndSettle();
		expect(find.text('第 1 / 10 題'), findsOneWidget);
		for (var i = 0; i < 5; i++) {
			await answer(tester, correctly: true);
		}

		// Assert
		expect(find.text('勝利！'), findsOneWidget);
		expect(find.text('收服了「inkblot」！'), findsOneWidget);
		expect(find.text('答對 5 / 5 題'), findsOneWidget);

		// Act: leave and open the bestiary
		await tester.tap(find.text('離開'));
		await tester.pumpAndSettle();
		await tester.tap(find.text('圖鑑'));
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('已收服 1 / 1'), findsOneWidget);
		expect(find.text('inkblot'), findsOneWidget);
		expect(find.text('普通・Lv 1'), findsOneWidget);
	});

	testWidgets('three wrong answers lose the battle and show feedback with icons', (tester) async {
		// Arrange
		await setUpApp();
		await seedDeck(learnedWords());
		await openTab(tester, '戰鬥');
		await tester.tap(find.byKey(Key('lobby.${testDeckId.value}')));
		await tester.pumpAndSettle();

		// Act: first wrong answer, inspect feedback before continuing
		final question = asking(tester).question;
		await tapOption(tester, (question.correctIndex + 1) % 4);
		await tester.pumpAndSettle();

		// Assert
		await bringIntoView(tester, find.byKey(const Key('battle.feedback')));
		expect(find.text('答錯了，受到攻擊！'), findsOneWidget);
		expect(find.byIcon(Icons.check_circle), findsOneWidget);
		expect(find.byIcon(Icons.cancel), findsOneWidget);

		// Act
		await bringIntoView(tester, find.byKey(const Key('battle.next')));
		await tester.tap(find.byKey(const Key('battle.next')));
		await tester.pumpAndSettle();
		await answer(tester, correctly: false);
		await answer(tester, correctly: false);

		// Assert
		expect(find.text('落敗……'), findsOneWidget);
		expect(find.byKey(const Key('battle.capture')), findsNothing);
	});

	testWidgets('progress screen shows stats, mastery legend, charts and data tables', (tester) async {
		// Arrange
		await setUpApp();
		await seedDeck([
			newTestCard(id: 'new'),
			reviewTestCard(id: 'due', dueAt: DateTime(2026, 11, 30), scheduledDays: 30),
		]);
		await locator<StudyService>().submitReview(const CardId('due'), Rating.good, QueueType.daily);

		// Act
		await openTab(tester, '進度');

		// Assert
		expect(find.text('學習進度'), findsOneWidget);
		expect(find.text('新卡 1 張（50%）'), findsOneWidget);
		expect(find.byKey(const Key('progress.forecast')), findsOneWidget);
		final historyTable = find.descendant(of: find.byKey(const Key('progress.history')), matching: find.text('數據表'));
		await bringIntoView(tester, historyTable);
		expect(find.text('最多 1'), findsWidgets);

		// Act: open the history data table
		await tester.tap(historyTable);
		await tester.pumpAndSettle();

		// Assert: today's single answer appears as a row
		expect(find.descendant(of: find.byKey(const Key('progress.history')), matching: find.text('12/1')), findsWidgets);
	});

	testWidgets('progress charts switch between a week and a month (FR-10)', (tester) async {
		// Arrange
		await setUpApp();
		await seedDeck([reviewTestCard(id: 'due', dueAt: DateTime(2026, 12, 20), scheduledDays: 30)]);
		await openTab(tester, '進度');
		final forecast = find.byKey(const Key('progress.forecast'));
		final history = find.byKey(const Key('progress.history'));
		final month = find.byKey(const Key('progress.range.month'));
		final week = find.byKey(const Key('progress.range.week'));
		expect(find.text('未來 7 天到期'), findsOneWidget);
		expect(find.descendant(of: forecast, matching: find.text('最多 0')), findsOneWidget, reason: 'the card is due outside the first week');

		// Act
		await tester.ensureVisible(month);
		await tester.pumpAndSettle();
		await tester.tap(month);
		await tester.pumpAndSettle();

		// Assert: both charts cover 30 days; the card due on 12/20 now shows up
		expect(find.text('未來 30 天到期'), findsOneWidget);
		expect(find.descendant(of: forecast, matching: find.text('最多 1')), findsOneWidget);
		await bringIntoView(tester, history);
		expect(find.text('近 30 天作答'), findsOneWidget);
		expect(find.descendant(of: history, matching: find.text('11/2')), findsOneWidget, reason: 'first axis label');
		expect(find.descendant(of: history, matching: find.text('12/1')), findsOneWidget, reason: 'last axis label');

		// Act: scroll back up (the list disposed the toggle) and pick a week
		await tester.scrollUntilVisible(week, -100);
		await tester.ensureVisible(week);
		await tester.pumpAndSettle();
		await tester.tap(week);
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('未來 7 天到期'), findsOneWidget);
	});

	testWidgets('monster avatars render for every rarity and as a silhouette', (tester) async {
		// Arrange
		final species = [
			testSpecies(id: 'a'),
			testSpecies(id: 'b', rarity: Rarity.rare),
			testSpecies(id: 'c', rarity: Rarity.epic),
		];

		// Act
		await tester.pumpWidget(MaterialApp(
			home: Directionality(
				textDirection: TextDirection.ltr,
				child: Row(children: [
					for (final s in species) MonsterAvatar(species: s, size: 60),
					MonsterAvatar(species: species.first, size: 60, silhouette: true),
				]),
			),
		));

		// Assert
		expect(tester.takeException(), isNull);
		expect(find.byType(MonsterAvatar), findsNWidgets(4));
	});
}
