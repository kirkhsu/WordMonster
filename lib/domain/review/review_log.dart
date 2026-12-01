import '../shared/ids.dart';
import '../srs/card_state.dart';
import '../srs/rating.dart';
import '../srs/review_source.dart';

/// Immutable, append-only record of a single answer (BR-02).
final class ReviewLog {
	ReviewLog({
		required this.id,
		required this.cardId,
		required this.rating,
		required this.source,
		required this.reviewedAt,
		required this.stateBefore,
		required this.scheduledDays,
		required this.affectsSchedule,
	}) {
		if (scheduledDays < 0) {
			throw ArgumentError.value(scheduledDays, 'scheduledDays', 'must not be negative');
		}
	}

	final LogId id;
	final CardId cardId;
	final Rating rating;
	final ReviewSource source;
	final DateTime reviewedAt;
	final CardState stateBefore;

	/// Card interval in days after this review (unchanged when
	/// [affectsSchedule] is false).
	final int scheduledDays;

	/// False when BR-04 decided this practice answer must not reschedule.
	final bool affectsSchedule;

	bool get isCorrect => rating.isCorrect;
}
