import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:word_monster/app/app.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/application/ports/pronunciation_player.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_learner_repository.dart';

import '../helpers/apkg_builder.dart';
import '../helpers/card_fixtures.dart';
import '../helpers/test_doubles.dart';
import 'app_harness.dart';

void main() {
	Future<void> bringIntoView(WidgetTester tester, Finder finder) async {
		await tester.scrollUntilVisible(finder, 100, scrollable: find.byType(Scrollable).first);
		await tester.ensureVisible(finder);
		await tester.pumpAndSettle();
	}

	Future<void> openDeckMenu(WidgetTester tester, String item) async {
		await tester.tap(find.byKey(Key('deck.menu.${testDeckId.value}')));
		await tester.pumpAndSettle();
		await tester.tap(find.text(item));
		await tester.pumpAndSettle();
	}

	Future<void> openDecks(WidgetTester tester) async {
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();
		await tester.tap(find.text('卡組'));
		await tester.pumpAndSettle();
	}

	testWidgets('settings: change the new-card limit and enable the reminder', (tester) async {
		// Arrange
		final reminders = FakeReminderScheduler();
		await setUpApp(reminders: reminders);
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();

		// Act
		await tester.tap(find.byKey(const Key('today.settings')));
		await tester.pumpAndSettle();
		await tester.drag(find.byKey(const Key('settings.newLimit')), const Offset(-1000, 0));
		await tester.pumpAndSettle();
		await bringIntoView(tester, find.byKey(const Key('settings.reminder')));
		await tester.tap(find.byKey(const Key('settings.reminder')));
		await tester.pumpAndSettle();
		await bringIntoView(tester, find.byKey(const Key('settings.save')));
		await tester.tap(find.byKey(const Key('settings.save')));
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('設定已儲存'), findsOneWidget);
		final saved = (await DriftLearnerRepository(locator<AppDatabase>()).load()).settings;
		expect(saved.dailyNewLimit, 0);
		expect(saved.reminderEnabled, isTrue);
		expect(reminders.scheduledAt, ReminderTime(hour: 20, minute: 0));
		expect(reminders.scheduledBody, '今天的單字在等你，來複習吧！');
	});

	testWidgets('settings: an unsupported platform disables the reminder switch', (tester) async {
		// Arrange
		await setUpApp(reminders: FakeReminderScheduler(isSupported: false));
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();

		// Act
		await tester.tap(find.byKey(const Key('today.settings')));
		await tester.pumpAndSettle();
		await bringIntoView(tester, find.byKey(const Key('settings.reminder')));

		// Assert
		expect(find.text('這個平台不支援定時提醒'), findsOneWidget);
		expect(tester.widget<SwitchListTile>(find.byKey(const Key('settings.reminder'))).onChanged, isNull);
	});

	testWidgets('card browser: search, pronounce, edit and delete', (tester) async {
		// Arrange
		final pronunciation = FakePronunciationPlayer();
		await setUpApp(pronunciation: pronunciation);
		await seedDeck([
			newTestCard(id: 'a', headword: 'abandon'),
			newTestCard(id: 'b', headword: 'abate'),
			newTestCard(id: 'c', headword: 'zeal'),
		]);
		await openDecks(tester);

		// Act: browse and search
		await openDeckMenu(tester, '瀏覽卡片');
		expect(find.text('zeal'), findsOneWidget);
		await tester.enterText(find.byKey(const Key('cards.search')), 'ab');
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('abandon'), findsOneWidget);
		expect(find.text('abate'), findsOneWidget);
		expect(find.text('zeal'), findsNothing);

		// Act: pronounce
		await tester.tap(find.descendant(of: find.byKey(const Key('card.a')), matching: find.byKey(const Key('pronounce'))));
		await tester.pumpAndSettle();
		expect(pronunciation.pronounced, ['abandon']);

		// Act: edit the meaning
		await tester.tap(find.text('abandon'));
		await tester.pumpAndSettle();
		expect(find.text('編輯單字'), findsOneWidget);
		await tester.enterText(find.byKey(const Key('card.meaning')), '拋棄');
		await tester.tap(find.byKey(const Key('card.save')));
		await tester.pumpAndSettle();
		expect((await DriftCardRepository(locator<AppDatabase>()).findById(const CardId('a')))!.content.meaningZh, '拋棄');

		// Act: delete after confirmation
		await tester.tap(find.byKey(const Key('card.delete.b')));
		await tester.pumpAndSettle();
		expect(find.text('刪除「abate」？'), findsOneWidget);
		await tester.tap(find.byKey(const Key('card.confirmDelete')));
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('abate'), findsNothing);
		expect(await DriftCardRepository(locator<AppDatabase>()).findById(const CardId('b')), isNull);
	});

	testWidgets('study card offers pronunciation and reports when it is unavailable', (tester) async {
		// Arrange
		final pronunciation = FakePronunciationPlayer()..result = PronunciationResult.unavailable;
		await setUpApp(pronunciation: pronunciation);
		await seedDeck([newTestCard(id: 'a', headword: 'zeal')]);
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('today.startDaily')));
		await tester.pumpAndSettle();

		// Act
		await tester.tap(find.byKey(const Key('pronounce')));
		await tester.pumpAndSettle();

		// Assert
		expect(pronunciation.pronounced, ['zeal']);
		expect(find.text('這張卡片沒有錄音，而且這台裝置不支援語音合成。'), findsOneWidget);
	});

	testWidgets('study card reads the English example after the answer is revealed (FR-12)', (tester) async {
		// Arrange
		final pronunciation = FakePronunciationPlayer()..result = PronunciationResult.unavailable;
		await setUpApp(pronunciation: pronunciation);
		await seedDeck([
			Card.createNew(
				id: const CardId('a'),
				deckId: testDeckId,
				content: WordContent(headword: 'abandon', meaningZh: '放棄', exampleSentence: 'They abandoned the ship. 他們棄船了。'),
			),
		]);
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('today.startDaily')));
		await tester.pumpAndSettle();
		expect(find.byKey(const Key('pronounce.example')), findsNothing, reason: 'the example is part of the answer');

		// Act
		await tester.tap(find.byKey(const Key('study.reveal')));
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('pronounce.example')));
		await tester.pumpAndSettle();

		// Assert
		expect(pronunciation.pronounced, ['example:They abandoned the ship. 他們棄船了。']);
		expect(find.text('這台裝置不支援語音合成，無法朗讀例句。'), findsOneWidget);
	});

	testWidgets('study card offers no example button when the example has no English', (tester) async {
		// Arrange
		await setUpApp();
		await seedDeck([
			Card.createNew(
				id: const CardId('a'),
				deckId: testDeckId,
				content: WordContent(headword: 'abandon', meaningZh: '放棄', exampleSentence: '他放棄了。'),
			),
		]);
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('today.startDaily')));
		await tester.pumpAndSettle();

		// Act
		await tester.tap(find.byKey(const Key('study.reveal')));
		await tester.pumpAndSettle();

		// Assert
		expect(find.byKey(const Key('study.example')), findsOneWidget);
		expect(find.byKey(const Key('pronounce.example')), findsNothing);
	});

	testWidgets('import into an existing deck skips words it already has', (tester) async {
		// Arrange
		final picker = FakeFilePicker();
		final workDir = await setUpApp(picker: picker);
		await seedDeck([newTestCard(id: 'existing', headword: 'abandon')], name: '我的 GRE');
		final apkg = await tester.runAsync(() => ApkgBuilder(workDir).build(
			noteTypes: const {'Vocab': ['word', 'definition']},
			notes: const [
				TestNote(1, 'Vocab', ['abandon', '放棄']),
				TestNote(2, 'Vocab', ['abate', '減輕']),
			],
		));
		picker.path = apkg!.path;
		await openDecks(tester);
		await tester.tap(find.byKey(const Key('decks.import')));
		await tester.pumpAndSettle();
		await tester.runAsync(() async {
			await tester.tap(find.byKey(const Key('import.pick')));
			await Future<void>.delayed(const Duration(milliseconds: 300));
		});
		await tester.pumpAndSettle();

		// Act: choose the existing deck as target
		await bringIntoView(tester, find.byKey(const Key('import.target')));
		await tester.tap(find.byKey(const Key('import.target')));
		await tester.pumpAndSettle();
		await tester.tap(find.text('我的 GRE').last);
		await tester.pumpAndSettle();
		await bringIntoView(tester, find.byKey(const Key('import.start')));
		await tester.runAsync(() async {
			await tester.tap(find.byKey(const Key('import.start')));
			await Future<void>.delayed(const Duration(milliseconds: 300));
		});
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('成功 1・略過 1・失敗 0'), findsOneWidget);
		final cards = await DriftCardRepository(locator<AppDatabase>()).findNew(testDeckId, 10);
		expect(cards.map((c) => c.content.headword), ['abandon', 'abate']);
	});
}
