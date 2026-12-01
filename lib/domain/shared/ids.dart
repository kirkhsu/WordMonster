/// Strongly typed identifiers and references used across the domain layer.
///
/// Implemented as extension types: zero runtime cost, but the compiler
/// prevents accidentally passing a [DeckId] where a [CardId] is expected.
library;

extension type const CardId(String value) {}

extension type const DeckId(String value) {}

extension type const LogId(String value) {
	/// A review log is naturally identified by its card and review instant,
	/// because the same card cannot be reviewed twice in the same microsecond.
	factory LogId.of(CardId cardId, DateTime reviewedAt) =>
		LogId('${cardId.value}@${reviewedAt.toUtc().microsecondsSinceEpoch}');
}

/// Reference to an audio file managed by the MediaStore port.
extension type const AudioRef(String path) {}
