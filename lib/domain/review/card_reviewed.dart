import '../shared/domain_event.dart';
import '../shared/ids.dart';
import '../shared/study_day.dart';
import '../srs/rating.dart';
import '../srs/review_source.dart';

/// Raised by Card for every recorded answer, regardless of source.
final class CardReviewed extends DomainEvent {
	const CardReviewed({
		required this.cardId,
		required this.rating,
		required this.source,
		required this.wasNew,
		required this.studyDay,
		required super.occurredAt,
	});

	final CardId cardId;
	final Rating rating;
	final ReviewSource source;

	/// True when this review moved the card out of the New state, i.e. it
	/// counts toward today's new-card limit (BR-03).
	final bool wasNew;

	final StudyDay studyDay;
}
