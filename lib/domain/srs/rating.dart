/// Self-assessed (or game-derived) answer quality. Values match FSRS (1..4).
enum Rating {
	again(1),
	hard(2),
	good(3),
	easy(4);

	const Rating(this.value);

	final int value;

	/// Every rating except [again] counts as a correct answer.
	bool get isCorrect => this != Rating.again;
}
