import '../shared/domain_event.dart';
import '../shared/ids.dart';
import 'import_job.dart';

/// Raised when an import finished successfully.
final class ImportCompleted extends DomainEvent {
	const ImportCompleted({
		required this.deckId,
		required this.report,
		required super.occurredAt,
	});

	final DeckId deckId;
	final ImportReport report;
}
