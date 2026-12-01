import '../shared/domain_event.dart';
import '../shared/study_day.dart';

/// Raised when no card is left due today (Q-K). Handlers must be idempotent
/// per [studyDay], because the event may be raised more than once a day.
final class DailyQueueCompleted extends DomainEvent {
	const DailyQueueCompleted({required this.studyDay, required super.occurredAt});

	final StudyDay studyDay;
}
