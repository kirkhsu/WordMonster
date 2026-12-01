import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_review_log_repository.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/test_doubles.dart';

void main() {
	final start = DateTime(2026, 11, 1, 10);
	const otherDeck = DeckId('deck-2');

	late AppDatabase db;
	late DriftReviewLogRepository logs;

	setUp(() async {
		db = newTestDatabase();
		logs = DriftReviewLogRepository(db);
		await DriftCardRepository(db).saveAll([
			newTestCard(id: 'a'),
			newTestCard(id: 'b'),
			newTestCard(id: 'x', deckId: otherDeck),
		]);
	});

	tearDown(() => db.close());

	test('findRecentHistories keeps the newest logs per card within the window', () async {
		// Arrange
		for (var i = 0; i < 5; i++) {
			await logs.append(testLog('a', i.isEven ? Rating.again : Rating.good, start.add(Duration(days: i))));
		}
		await logs.append(testLog('b', Rating.good, start));

		// Act
		final histories = await logs.findRecentHistories(null, 3);

		// Assert
		final a = histories.singleWhere((h) => h.cardId == const CardId('a'));
		expect(a.logs.map((l) => l.reviewedAt), [
			start.add(const Duration(days: 4)),
			start.add(const Duration(days: 3)),
			start.add(const Duration(days: 2)),
		]);
		expect(a.logs.first.rating, Rating.again);
		expect(histories.singleWhere((h) => h.cardId == const CardId('b')).logs, hasLength(1));
	});

	test('findRecentHistories filters by deck', () async {
		// Arrange
		await logs.append(testLog('a', Rating.good, start));
		await logs.append(testLog('x', Rating.good, start));

		// Act
		final histories = await logs.findRecentHistories(otherDeck, 10);

		// Assert
		expect(histories.map((h) => h.cardId), [const CardId('x')]);
	});

	test('round-trips every field', () async {
		// Arrange
		final log = testLog('a', Rating.hard, start,
			stateBefore: CardState.learning, affectsSchedule: false, source: ReviewSource.battle);

		// Act
		await logs.append(log);
		final stored = (await logs.findRecentHistories(null, 1)).single.logs.single;

		// Assert
		expect(stored.id, log.id);
		expect(stored.rating, Rating.hard);
		expect(stored.source, ReviewSource.battle);
		expect(stored.stateBefore, CardState.learning);
		expect(stored.affectsSchedule, isFalse);
		expect(stored.reviewedAt, start);
	});

	test('rejects a duplicate log id', () async {
		// Arrange
		final log = testLog('a', Rating.good, start);
		await logs.append(log);

		// Act & Assert
		expect(logs.append(log), throwsA(isA<Exception>()));
	});

	test('rejects a non-positive window size', () {
		// Arrange & Act & Assert
		expect(logs.findRecentHistories(null, 0), throwsArgumentError);
	});

	test('logs are deleted together with their card (foreign key cascade)', () async {
		// Arrange
		await logs.append(testLog('a', Rating.good, start));

		// Act
		await (db.delete(db.cards)..where((t) => t.id.equals('a'))).go();

		// Assert
		expect(await logs.findRecentHistories(null, 10), isEmpty);
	});
}
