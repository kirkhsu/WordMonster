/// Learning state of a card (OOA: New / Learning / Review / Relearning).
///
/// `newCard` stands for OOA "New" because `new` is a reserved word in Dart.
enum CardState {
	newCard,
	learning,
	review,
	relearning;

	/// Learning and Relearning progress through short intra-day steps
	/// (e.g. 1 min, 10 min), so a card in these states has a learning step.
	bool get usesLearningSteps => this == CardState.learning || this == CardState.relearning;
}
