/// FSRS memory state of a learned card.
///
/// Invariants: [stability] is finite and > 0 (days);
/// [difficulty] is finite and within [minDifficulty, maxDifficulty].
/// Violations throw [ArgumentError] because only the scheduling algorithm or
/// persistence rehydration create this value (programming / data error).
final class MemoryState {
	MemoryState({
		required this.stability,
		required this.difficulty,
		required this.lastReviewedAt,
	}) {
		if (!stability.isFinite || stability <= 0) {
			throw ArgumentError.value(stability, 'stability', 'must be finite and greater than 0');
		}
		if (!difficulty.isFinite || difficulty < minDifficulty || difficulty > maxDifficulty) {
			throw ArgumentError.value(
				difficulty,
				'difficulty',
				'must be within [$minDifficulty, $maxDifficulty]',
			);
		}
	}

	static const double minDifficulty = 1.0;
	static const double maxDifficulty = 10.0;

	final double stability;
	final double difficulty;
	final DateTime lastReviewedAt;

	@override
	bool operator ==(Object other) =>
		other is MemoryState &&
		other.stability == stability &&
		other.difficulty == difficulty &&
		other.lastReviewedAt == lastReviewedAt;

	@override
	int get hashCode => Object.hash(stability, difficulty, lastReviewedAt);
}
