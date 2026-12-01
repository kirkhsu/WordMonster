/// Business rule violations raised by the domain layer.
///
/// Programming errors (broken invariants that callers must never trigger,
/// e.g. an algorithm returning an invalid value) use [ArgumentError] or
/// [StateError] instead, so they are not mistaken for user-facing failures.
sealed class DomainException implements Exception {
	const DomainException(this.message);

	final String message;

	@override
	String toString() => '$runtimeType: $message';
}

final class CardNotFoundException extends DomainException {
	const CardNotFoundException(super.message);
}

final class DeckNotFoundException extends DomainException {
	const DeckNotFoundException(super.message);
}

final class InvalidDeckNameException extends DomainException {
	const InvalidDeckNameException(super.message);
}

/// BR-11: built-in deck content is read-only.
final class DeckNotEditableException extends DomainException {
	const DeckNotEditableException(super.message);
}

final class InvalidWordContentException extends DomainException {
	const InvalidWordContentException(super.message);
}

/// BR-12: a battle needs at least four learned cards.
final class InsufficientLearnedCardsException extends DomainException {
	const InsufficientLearnedCardsException(super.message);
}

final class BattleNotInProgressException extends DomainException {
	const BattleNotInProgressException(super.message);
}

final class QuestionAlreadyAnsweredException extends DomainException {
	const QuestionAlreadyAnsweredException(super.message);
}

final class InvalidStudySettingsException extends DomainException {
	const InvalidStudySettingsException(super.message);
}
