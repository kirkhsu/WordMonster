import 'dart:io';

import 'package:flutter/widgets.dart' show Key, Scrollable, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/app/app.dart';
import 'package:word_monster/application/ports/infrastructure_exception.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/l10n/generated/app_localizations_zh.dart';
import 'package:word_monster/presentation/common/error_messages.dart';

import '../helpers/apkg_builder.dart';
import '../helpers/card_fixtures.dart';
import 'app_harness.dart';

void main() {
	Future<void> openDecks(WidgetTester tester) async {
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();
		await tester.tap(find.text('卡組'));
		await tester.pumpAndSettle();
	}

	testWidgets('create a deck, add a word, then delete the deck after confirmation', (tester) async {
		// Arrange
		await setUpApp();
		await openDecks(tester);
		expect(find.textContaining('還沒有卡組'), findsOneWidget);

		// Act: create
		await tester.tap(find.byKey(const Key('decks.create')));
		await tester.pumpAndSettle();
		await tester.enterText(find.byKey(const Key('deck.nameField')), '我的單字');
		await tester.tap(find.byKey(const Key('deck.saveName')));
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('我的單字'), findsOneWidget);
		expect(find.textContaining('新卡 0'), findsOneWidget);

		// Act: add a word through the deck menu
		await tester.tap(_deckMenu);
		await tester.pumpAndSettle();
		await tester.tap(find.text('新增單字'));
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('card.save')));
		await tester.pumpAndSettle();
		expect(find.text('請填寫單字與中文釋義，且每個欄位不可超過長度上限。'), findsOneWidget);
		await tester.enterText(find.byKey(const Key('card.headword')), 'zeal');
		await tester.enterText(find.byKey(const Key('card.meaning')), '熱忱');
		await tester.tap(find.byKey(const Key('card.save')));
		await tester.pumpAndSettle();

		// Assert
		expect(find.textContaining('新卡 1'), findsOneWidget);

		// Act: delete, cancel first, then confirm
		await tester.tap(_deckMenu);
		await tester.pumpAndSettle();
		await tester.tap(find.text('刪除卡組'));
		await tester.pumpAndSettle();
		expect(find.text('刪除「我的單字」？'), findsOneWidget);
		await tester.tap(find.text('取消'));
		await tester.pumpAndSettle();
		expect(find.text('我的單字'), findsOneWidget);
		await tester.tap(_deckMenu);
		await tester.pumpAndSettle();
		await tester.tap(find.text('刪除卡組'));
		await tester.pumpAndSettle();
		await tester.tap(find.byKey(const Key('deck.confirmDelete')));
		// Deleting removes the deck's media folder; real file I/O only completes
		// while real time passes (runAsync), then the list reloads.
		for (var i = 0; i < 5; i++) {
			await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
			await tester.pump();
		}
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('我的單字'), findsNothing);
		expect(find.textContaining('還沒有卡組'), findsOneWidget);
	});

	testWidgets('shows deck statistics for existing cards', (tester) async {
		// Arrange
		await setUpApp();
		await seedDeck([
			newTestCard(id: 'n'),
			reviewTestCard(id: 'l', dueAt: DateTime(2026, 12, 2), state: CardState.learning, scheduledDays: 0),
			reviewTestCard(id: 'm', dueAt: DateTime(2026, 12, 20), scheduledDays: 30),
		]);

		// Act
		await openDecks(tester);

		// Assert
		expect(find.text('GRE'), findsOneWidget);
		expect(find.textContaining('新卡 1・學習中 1・已熟練 1'), findsOneWidget);
	});

	testWidgets('imports an Anki package through preview, mapping and report', (tester) async {
		// Arrange
		final picker = FakeFilePicker();
		final workDir = await setUpApp(picker: picker);
		final apkg = await tester.runAsync(() => ApkgBuilder(workDir).build(
			noteTypes: const {'红宝书': ['单词', '音标', '解释', 'Audio']},
			notes: const [
				TestNote(1, '红宝书', ['abandon', "[ə'bændən]", 'v. 放弃', '[sound:abandon.mp3]']),
				TestNote(2, '红宝书', ['abate', "[ə'beit]", 'v. 减轻', '']),
			],
			media: {'abandon.mp3': List<int>.filled(100, 1)},
			deckName: '极品GRE红宝书',
		));
		picker.path = apkg!.path;
		await openDecks(tester);

		// Act: open import and pick the file
		await tester.tap(find.byKey(const Key('decks.import')));
		await tester.pumpAndSettle();
		await tester.runAsync(() async {
			await tester.tap(find.byKey(const Key('import.pick')));
			await Future<void>.delayed(const Duration(milliseconds: 500));
		});
		await tester.pumpAndSettle();

		// Assert: preview with the suggested Chinese mapping and a sample
		expect(find.text('极品GRE红宝书・共 2 筆'), findsOneWidget);
		expect(find.descendant(of: find.byKey(const Key('import.field.headword')), matching: find.text('单词')), findsOneWidget);
		expect(find.descendant(of: find.byKey(const Key('import.field.meaning')), matching: find.text('解释')), findsOneWidget);
		expect(find.descendant(of: find.byKey(const Key('import.sample')), matching: find.text('abandon')), findsOneWidget);

		// Act: import
		await tester.scrollUntilVisible(find.byKey(const Key('import.start')), 200, scrollable: find.byType(Scrollable).first);
		await tester.runAsync(() async {
			await tester.tap(find.byKey(const Key('import.start')));
			await Future<void>.delayed(const Duration(milliseconds: 800));
		});
		await tester.pumpAndSettle();

		// Assert: report, then the new deck in the list
		expect(find.text('成功 2・略過 0・失敗 0'), findsOneWidget);
		await tester.tap(find.text('完成'));
		await tester.pumpAndSettle();
		expect(find.text('极品GRE红宝书'), findsOneWidget);
		expect(find.textContaining('新卡 2'), findsOneWidget);
	});

	testWidgets('shows a friendly message for a file that is not an Anki package', (tester) async {
		// Arrange
		final picker = FakeFilePicker();
		final workDir = await setUpApp(picker: picker);
		final bogus = File('${workDir.path}/notes.apkg')..writeAsStringSync('not a zip');
		picker.path = bogus.path;
		await openDecks(tester);
		await tester.tap(find.byKey(const Key('decks.import')));
		await tester.pumpAndSettle();

		// Act
		await tester.runAsync(() async {
			await tester.tap(find.byKey(const Key('import.pick')));
			await Future<void>.delayed(const Duration(milliseconds: 300));
		});
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('這不是有效的 Anki 卡組檔案。'), findsOneWidget);
	});

	test('ErrorMessages maps known errors and hides unexpected details', () {
		// Arrange
		final l10n = AppLocalizationsZh();

		// Act & Assert
		expect(ErrorMessages.of(l10n, const UnsupportedPackageVersionException('x')), contains('支援舊版 Anki'));
		expect(ErrorMessages.of(l10n, const StorageFullException('x')), '裝置儲存空間不足。');
		expect(ErrorMessages.of(l10n, const InvalidDeckNameException('deck name must not be blank')), '卡組名稱不可空白，且不可超過 100 個字。');
		expect(ErrorMessages.of(l10n, StateError('secret internal detail')), isNot(contains('secret')));
	});
}

/// The popup menu of the (only) deck tile.
final Finder _deckMenu = find.byWidgetPredicate(
	(widget) => widget.key is ValueKey<String> && (widget.key! as ValueKey<String>).value.startsWith('deck.menu.'),
);
