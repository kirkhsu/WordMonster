import 'dart:math';

import '../card/card.dart';
import '../monster/monster_species.dart';
import '../shared/domain_exception.dart';
import '../shared/ids.dart';
import '../shared/study_day.dart';
import 'battle_question.dart';
import 'battle_rules.dart';
import 'battle_session.dart';

/// Builds valid battles (BR-12): questions come from learned cards, due cards
/// first; distractors come from other cards of the same deck.
final class BattleSessionFactory {
	BattleSessionFactory({Random? random}) : _random = random ?? Random();

	/// Long meanings are shortened to their first line for answer buttons.
	static const int maxOptionLength = 80;

	final Random _random;

	/// Throws [InsufficientLearnedCardsException] when fewer than
	/// [BattleRules.minLearnedCards] learned cards exist, or when no question
	/// can be built because the deck lacks distinct distractors.
	BattleSession create({
		required BattleSessionId id,
		required DeckId deckId,
		required List<Card> learnedCards,
		required List<Card> distractorPool,
		required MonsterSpecies enemy,
		required BattleRules rules,
		required DateTime now,
	}) {
		final learned = learnedCards.where((card) => card.isLearned && card.deckId == deckId).toList();
		if (learned.length < BattleRules.minLearnedCards) {
			throw InsufficientLearnedCardsException(
				'A battle needs at least ${BattleRules.minLearnedCards} learned cards, found ${learned.length}',
			);
		}

		final today = StudyDay.of(now);
		final due = learned.where((card) => card.isDue(today)).toList()..shuffle(_random);
		final others = learned.where((card) => !card.isDue(today)).toList()..shuffle(_random);
		final pool = {for (final card in [...learned, ...distractorPool]) card.id: card}.values.toList();

		final questions = <BattleQuestion>[];
		for (final card in [...due, ...others]) {
			if (questions.length == rules.questionCount) {
				break;
			}
			final question = _buildQuestion(card, pool);
			if (question != null) {
				questions.add(question);
			}
		}
		if (questions.isEmpty) {
			throw const InsufficientLearnedCardsException('The deck has too few distinct words to build questions');
		}
		return BattleSession.start(id: id, deckId: deckId, enemy: enemy, questions: questions, rules: rules);
	}

	/// Tries a random direction first, then the other one. Returns null when
	/// neither direction has three distinct distractors.
	BattleQuestion? _buildQuestion(Card card, List<Card> pool) {
		final directions = _random.nextBool()
			? const [QuestionDirection.enToZh, QuestionDirection.zhToEn]
			: const [QuestionDirection.zhToEn, QuestionDirection.enToZh];
		for (final direction in directions) {
			final answer = _optionText(card, direction);
			final distractors = pool
				.where((other) => other.id != card.id)
				.map((other) => _optionText(other, direction))
				.where((text) => text != answer)
				.toSet()
				.toList()
				..shuffle(_random);
			if (distractors.length < BattleQuestion.optionCount - 1) {
				continue;
			}
			final options = [answer, ...distractors.take(BattleQuestion.optionCount - 1)]..shuffle(_random);
			return BattleQuestion(
				cardId: card.id,
				direction: direction,
				prompt: direction == QuestionDirection.enToZh
					? card.content.headword
					: _optionText(card, QuestionDirection.enToZh),
				options: options,
				correctIndex: options.indexOf(answer),
			);
		}
		return null;
	}

	/// enToZh options are meanings; zhToEn options are headwords.
	static String _optionText(Card card, QuestionDirection direction) {
		if (direction == QuestionDirection.zhToEn) {
			return card.content.headword;
		}
		final firstLine = card.content.meaningZh.split('\n').first.trim();
		return firstLine.length <= maxOptionLength ? firstLine : '${firstLine.substring(0, maxOptionLength - 1)}…';
	}
}
