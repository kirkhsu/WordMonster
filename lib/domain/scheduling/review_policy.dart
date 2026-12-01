import '../srs/rating.dart';
import '../srs/review_source.dart';
import 'review_context.dart';

/// Decides whether an answer may change a card's schedule (BR-04).
abstract interface class ReviewPolicy {
	bool shouldReschedule(ReviewContext context, Rating rating);

	static ReviewPolicy forSource(ReviewSource source) => switch (source) {
		ReviewSource.study => const StandardReviewPolicy(),
		ReviewSource.weakPractice || ReviewSource.battle => const PracticeReviewPolicy(),
	};
}

/// Regular study: every rating reschedules the card.
final class StandardReviewPolicy implements ReviewPolicy {
	const StandardReviewPolicy();

	@override
	bool shouldReschedule(ReviewContext context, Rating rating) => true;
}

/// Out-of-schedule practice (battle, weak-word practice):
/// a wrong answer always reschedules; a correct answer reschedules only when
/// the card is due today, so repeated easy wins cannot inflate intervals.
final class PracticeReviewPolicy implements ReviewPolicy {
	const PracticeReviewPolicy();

	@override
	bool shouldReschedule(ReviewContext context, Rating rating) =>
		rating == Rating.again || context.isDueToday;
}
