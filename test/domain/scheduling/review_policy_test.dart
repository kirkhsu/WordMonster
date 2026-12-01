import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

ReviewContext reviewContext({required bool isDueToday}) => ReviewContext(
	state: CardState.review,
	memory: MemoryState(stability: 10, difficulty: 5, lastReviewedAt: DateTime(2026, 11, 20)),
	isDueToday: isDueToday,
);

void main() {
	group('ReviewPolicy.forSource', () {
		test('maps study to standard and practice sources to practice policy', () {
			// Arrange & Act
			final study = ReviewPolicy.forSource(ReviewSource.study);
			final weak = ReviewPolicy.forSource(ReviewSource.weakPractice);
			final battle = ReviewPolicy.forSource(ReviewSource.battle);

			// Assert
			expect(study, isA<StandardReviewPolicy>());
			expect(weak, isA<PracticeReviewPolicy>());
			expect(battle, isA<PracticeReviewPolicy>());
		});
	});

	group('StandardReviewPolicy', () {
		test('always reschedules, even for a correct answer on a card not due', () {
			// Arrange
			const policy = StandardReviewPolicy();

			// Act
			final result = policy.shouldReschedule(reviewContext(isDueToday: false), Rating.easy);

			// Assert
			expect(result, isTrue);
		});
	});

	group('PracticeReviewPolicy (BR-04)', () {
		const policy = PracticeReviewPolicy();

		test('reschedules a correct answer when the card is due today', () {
			// Arrange
			final context = reviewContext(isDueToday: true);

			// Act
			final result = policy.shouldReschedule(context, Rating.good);

			// Assert
			expect(result, isTrue);
		});

		test('reschedules a wrong answer even when the card is not due', () {
			// Arrange
			final context = reviewContext(isDueToday: false);

			// Act
			final result = policy.shouldReschedule(context, Rating.again);

			// Assert
			expect(result, isTrue);
		});

		test('does not reschedule a correct answer when the card is not due', () {
			// Arrange
			final context = reviewContext(isDueToday: false);

			// Act
			final good = policy.shouldReschedule(context, Rating.good);
			final easy = policy.shouldReschedule(context, Rating.easy);

			// Assert
			expect(good, isFalse);
			expect(easy, isFalse);
		});
	});

	group('ReviewContext', () {
		test('rejects a new card that carries a memory state', () {
			// Arrange
			ReviewContext create() => ReviewContext(
				state: CardState.newCard,
				memory: MemoryState(stability: 1, difficulty: 5, lastReviewedAt: DateTime(2026)),
				isDueToday: false,
			);

			// Act & Assert
			expect(create, throwsArgumentError);
		});

		test('rejects a learned card without a memory state', () {
			// Arrange
			ReviewContext create() =>
				ReviewContext(state: CardState.review, memory: null, isDueToday: true);

			// Act & Assert
			expect(create, throwsArgumentError);
		});
	});
}
