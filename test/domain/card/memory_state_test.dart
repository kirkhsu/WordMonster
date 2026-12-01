import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

void main() {
	final reviewedAt = DateTime(2026, 12, 1, 10);

	group('MemoryState', () {
		test('accepts values within range', () {
			// Arrange & Act
			final memory = MemoryState(stability: 3.5, difficulty: 10, lastReviewedAt: reviewedAt);

			// Assert
			expect(memory.stability, 3.5);
			expect(memory.difficulty, 10);
		});

		test('rejects non-positive stability', () {
			// Arrange
			MemoryState create() => MemoryState(stability: 0, difficulty: 5, lastReviewedAt: reviewedAt);

			// Act & Assert
			expect(create, throwsArgumentError);
		});

		test('rejects NaN stability', () {
			// Arrange
			MemoryState create() =>
				MemoryState(stability: double.nan, difficulty: 5, lastReviewedAt: reviewedAt);

			// Act & Assert
			expect(create, throwsArgumentError);
		});

		test('rejects difficulty outside [1, 10]', () {
			// Arrange
			MemoryState tooLow() => MemoryState(stability: 1, difficulty: 0.5, lastReviewedAt: reviewedAt);
			MemoryState tooHigh() => MemoryState(stability: 1, difficulty: 10.5, lastReviewedAt: reviewedAt);

			// Act & Assert
			expect(tooLow, throwsArgumentError);
			expect(tooHigh, throwsArgumentError);
		});
	});
}
