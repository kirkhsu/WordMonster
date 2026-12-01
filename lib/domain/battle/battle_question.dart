import '../shared/domain_exception.dart';
import '../shared/ids.dart';

enum QuestionDirection {
	/// Show the English headword, choose the Chinese meaning.
	enToZh,

	/// Show the Chinese meaning, choose the English headword.
	zhToEn,
}

/// One multiple-choice question (E-07).
///
/// Invariants: exactly [optionCount] pairwise distinct options;
/// 0 <= correctIndex < optionCount.
final class BattleQuestion {
	BattleQuestion({
		required this.cardId,
		required this.direction,
		required this.prompt,
		required List<String> options,
		required this.correctIndex,
	}) : options = List<String>.unmodifiable(options) {
		if (options.length != optionCount || options.toSet().length != optionCount) {
			throw ArgumentError('A question needs $optionCount distinct options');
		}
		RangeError.checkValidIndex(correctIndex, options, 'correctIndex');
	}

	static const int optionCount = 4;

	final CardId cardId;
	final QuestionDirection direction;
	final String prompt;
	final List<String> options;
	final int correctIndex;
	int? _answeredIndex;

	int? get answeredIndex => _answeredIndex;
	bool get isAnswered => _answeredIndex != null;

	/// Checks an answer without recording it. Throws [RangeError] for an
	/// index outside the options.
	bool isCorrectIndex(int index) {
		RangeError.checkValidIndex(index, options, 'index');
		return index == correctIndex;
	}

	/// Records the answer once. Throws [QuestionAlreadyAnsweredException] on a
	/// second answer and [RangeError] for an invalid index.
	bool answer(int index) {
		final correct = isCorrectIndex(index);
		if (isAnswered) {
			throw const QuestionAlreadyAnsweredException('This question was already answered');
		}
		_answeredIndex = index;
		return correct;
	}
}
