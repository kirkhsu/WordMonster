import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/app/app.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/application/study/study_service.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_review_log_repository.dart';
import 'package:word_monster/presentation/study/study_bloc.dart';

import '../helpers/card_fixtures.dart';
import 'app_harness.dart';

void main() {
	testWidgets('home shows today\'s workload and a full daily session updates it', (tester) async {
		// Arrange
		await setUpApp();
		await seedDeck([
			reviewTestCard(id: 'due', dueAt: DateTime(2026, 11, 30)),
			newTestCard(id: 'n1', headword: 'abate'),
			newTestCard(id: 'n2', headword: 'abhor'),
		]);
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();

		// Assert: due 1, new 2, Lv 1
		expect(find.text('今日學習'), findsOneWidget);
		expect(find.text('Lv 1'), findsOneWidget);
		expect(find.text('1'), findsOneWidget);
		expect(find.text('2'), findsOneWidget);

		// Act: study all three cards
		await tester.tap(find.byKey(const Key('today.startDaily')));
		await tester.pumpAndSettle();
		for (var i = 0; i < 3; i++) {
			expect(find.byKey(const Key('study.meaning')), findsNothing);
			await tester.tap(find.byKey(const Key('study.reveal')));
			await tester.pumpAndSettle();
			expect(find.byKey(const Key('study.meaning')), findsOneWidget);
			await tester.tap(find.byKey(const Key('study.rate.good')));
			await tester.pumpAndSettle();
		}

		// Assert: completion with daily bonus
		expect(find.text('本次作答 3 張，答對 3 張'), findsOneWidget);
		expect(find.text('完成今日複習，獲得額外經驗值！'), findsOneWidget);

		// Act: back home
		await tester.tap(find.text('回到首頁'));
		await tester.pumpAndSettle();

		// Assert: nothing left, 3 answered today
		expect(find.text('今天的卡片都完成了！'), findsOneWidget);
		expect(find.text('3'), findsOneWidget);
	});

	testWidgets('weak practice without history says there is nothing to review', (tester) async {
		// Arrange
		await setUpApp();
		await tester.pumpWidget(const WordMonsterApp());
		await tester.pumpAndSettle();

		// Act
		await tester.tap(find.byKey(const Key('today.startWeak')));
		await tester.pumpAndSettle();

		// Assert
		expect(find.text('目前沒有需要複習的卡片'), findsOneWidget);
	});

	test('StudyBloc ignores a second rating while the first is being saved', () async {
		// Arrange
		await setUpApp();
		await seedDeck([newTestCard(id: 'a'), newTestCard(id: 'b', headword: 'abate')]);
		final bloc = StudyBloc(study: locator<StudyService>(), queueType: QueueType.daily);
		addTearDown(bloc.close);
		bloc.add(const StudyStarted());
		await bloc.stream.firstWhere((s) => s is StudyInProgress);
		bloc.add(const AnswerRevealed());
		await bloc.stream.firstWhere((s) => s is StudyInProgress && s.revealed);

		// Act
		bloc
			..add(const CardRated(Rating.good))
			..add(const CardRated(Rating.good));
		await bloc.stream.firstWhere((s) => s is StudyInProgress && !s.revealed);
		await Future<void>.delayed(const Duration(milliseconds: 50));

		// Assert
		final logs = await DriftReviewLogRepository(locator<AppDatabase>()).findRecentHistories(null, 10);
		expect(logs.expand((h) => h.logs), hasLength(1));
		expect((bloc.state as StudyInProgress).remaining, 1);
	});
}
