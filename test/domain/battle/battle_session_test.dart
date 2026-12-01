import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

import '../../helpers/monster_fixtures.dart';

void main() {
	final now = DateTime(2026, 12, 1, 10);

	/// Question i has its correct answer at index 0.
	BattleQuestion question(int i) => BattleQuestion(
		cardId: CardId('c$i'),
		direction: QuestionDirection.enToZh,
		prompt: 'word$i',
		options: ['right$i', 'x$i', 'y$i', 'z$i'],
		correctIndex: 0,
	);

	BattleSession battle({int questions = 10, int baseHp = 5}) => BattleSession.start(
		id: const BattleSessionId('b1'),
		deckId: const DeckId('deck-1'),
		enemy: testSpecies(baseHp: baseHp),
		questions: [for (var i = 0; i < questions; i++) question(i)],
		rules: BattleRules.defaults,
	);

	group('BattleSession (BR-09)', () {
		test('is won when the enemy hp reaches zero, raising BattleFinished once', () {
			// Arrange
			final session = battle(baseHp: 5);

			// Act
			late AnswerOutcome last;
			for (var i = 0; i < 5; i++) {
				last = session.answer(0, now);
			}

			// Assert
			expect(last.status, BattleStatus.won);
			expect(last.enemyHp.current, 0);
			expect(session.correctCount, 5);
			final event = session.pullDomainEvents().single as BattleFinished;
			expect(event.result, BattleStatus.won);
			expect(event.enemySpeciesId, const SpeciesId('inkblot'));
			expect(event.correctCount, 5);
			expect(event.questionCount, 5);
			expect(event.studyDay, StudyDay.of(now));
		});

		test('is lost when the learner runs out of hearts', () {
			// Arrange
			final session = battle();

			// Act
			session.answer(1, now);
			session.answer(0, now);
			session.answer(2, now);
			final last = session.answer(3, now);

			// Assert
			expect(last.isCorrect, isFalse);
			expect(last.correctIndex, 0);
			expect(last.status, BattleStatus.lost);
			expect(last.learnerHp.current, 0);
		});

		test('is escaped when questions run out with both sides alive', () {
			// Arrange: 3 questions cap the enemy hp at 3
			final session = battle(questions: 3, baseHp: 8);

			// Act
			session.answer(0, now);
			session.answer(1, now);
			final last = session.answer(0, now);

			// Assert
			expect(session.enemyHp.max, 3);
			expect(last.status, BattleStatus.escaped);
		});

		test('caps enemy hp at the number of questions so a perfect run wins', () {
			// Arrange
			final session = battle(questions: 4, baseHp: 8);

			// Act
			for (var i = 0; i < 4; i++) {
				session.answer(0, now);
			}

			// Assert
			expect(session.status, BattleStatus.won);
		});

		test('rejects answers after the battle ended and invalid indices', () {
			// Arrange
			final session = battle(questions: 1, baseHp: 1);

			// Act & Assert
			expect(() => session.answer(4, now), throwsRangeError);
			session.answer(0, now);
			expect(() => session.answer(0, now), throwsA(isA<BattleNotInProgressException>()));
			expect(() => session.currentQuestion, throwsA(isA<BattleNotInProgressException>()));
		});
	});

	group('BattleQuestion', () {
		test('rejects duplicate options and a second answer', () {
			// Arrange
			final q = question(0);

			// Act
			q.answer(0);

			// Assert
			expect(() => q.answer(1), throwsA(isA<QuestionAlreadyAnsweredException>()));
			expect(
				() => BattleQuestion(cardId: const CardId('c'), direction: QuestionDirection.zhToEn, prompt: 'p', options: const ['a', 'a', 'b', 'c'], correctIndex: 0),
				throwsArgumentError,
			);
		});
	});

	group('HitPoints', () {
		test('never drops below zero and validates bounds', () {
			// Arrange & Act
			final hp = HitPoints.full(3).damage(5);

			// Assert
			expect(hp.current, 0);
			expect(hp.isDepleted, isTrue);
			expect(() => HitPoints(current: 4, max: 3), throwsArgumentError);
			expect(() => HitPoints.full(3).damage(-1), throwsArgumentError);
		});
	});
}
