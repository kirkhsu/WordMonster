import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/card_fixtures.dart';
import '../../helpers/monster_fixtures.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);

	BattleSession create(List<Card> learned, {List<Card> pool = const [], int seed = 1, BattleRules rules = BattleRules.defaults}) =>
		BattleSessionFactory(random: Random(seed)).create(
			id: const BattleSessionId('b'),
			deckId: testDeckId,
			learnedCards: learned,
			distractorPool: pool,
			enemy: testSpecies(),
			rules: rules,
			now: now,
		);

	group('BattleSessionFactory (BR-12)', () {
		test('builds one valid question per learned card up to the question count', () {
			// Arrange
			final cards = learnedWords();

			// Act
			final session = create(cards);

			// Assert
			expect(session.questions, hasLength(10));
			expect(session.questions.map((q) => q.cardId).toSet(), hasLength(10));
			for (final q in session.questions) {
				final card = cards.firstWhere((c) => c.id == q.cardId);
				final expected = q.direction == QuestionDirection.enToZh ? card.content.meaningZh : card.content.headword;
				expect(q.options[q.correctIndex], expected);
				expect(q.options.toSet(), hasLength(4));
			}
		});

		test('asks due cards before cards that are not due', () {
			// Arrange
			final dueCards = learnedWords().take(2).map((c) => learnedWord(c.content.headword, c.content.meaningZh, dueAt: DateTime(2026, 11, 30))).toList();
			final notDue = learnedWords().skip(2).toList();
			const rules = BattleRules(questionCount: 2, learnerMaxHp: 3, damagePerCorrect: 1, damagePerWrong: 1);

			// Act
			final session = create([...notDue, ...dueCards], rules: rules);

			// Assert
			expect(session.questions.map((q) => q.cardId).toSet(), dueCards.map((c) => c.id).toSet());
		});

		test('uses new cards as distractors but never as questions', () {
			// Arrange
			final learned = learnedWords().take(4).toList();
			final fresh = [newTestCard(id: 'new-1', headword: 'zeal')];

			// Act
			final session = create(learned, pool: fresh);

			// Assert
			expect(session.questions.map((q) => q.cardId), isNot(contains(const CardId('new-1'))));
			expect(session.questions, hasLength(4));
		});

		test('throws when fewer than four learned cards exist', () {
			// Arrange
			final learned = learnedWords().take(3).toList();

			// Act & Assert
			expect(() => create(learned, pool: learnedWords().skip(3).toList()), throwsA(isA<InsufficientLearnedCardsException>()));
		});

		test('throws when the deck has no three distinct distractors', () {
			// Arrange: four cards that all share the same headword and meaning
			final clones = [for (var i = 0; i < 4; i++) reviewTestCard(id: 'clone-$i', dueAt: DateTime(2026, 12, 20))];

			// Act & Assert
			expect(() => create(clones), throwsA(isA<InsufficientLearnedCardsException>()));
		});

		test('shortens long meanings to their first line for answer options', () {
			// Arrange
			final long = learnedWord('verbose', '${'冗' * 100}\n第二行');
			final cards = [long, ...learnedWords().take(4)];

			// Act: try seeds until the long card is asked English -> Chinese
			BattleQuestion? asked;
			for (var seed = 0; seed < 50 && asked == null; seed++) {
				asked = create(cards, seed: seed).questions.where((q) => q.cardId == long.id && q.direction == QuestionDirection.enToZh).firstOrNull;
			}

			// Assert
			final option = asked!.options[asked.correctIndex];
			expect(option.length, BattleSessionFactory.maxOptionLength);
			expect(option, endsWith('…'));
			expect(option, isNot(contains('第二行')));
		});
	});
}
