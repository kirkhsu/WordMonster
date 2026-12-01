import '../shared/aggregate_root.dart';
import '../shared/ids.dart';
import 'import_completed.dart';

extension type const ImportJobId(String value) {}

/// How to treat a note whose headword already exists in the target deck (BR-10).
enum DuplicatePolicy {
	/// Keep the existing card, ignore the note.
	skip,

	/// Replace the existing card's content; its learning progress is kept.
	overwrite,
}

/// A failed import is rolled back as a whole and never stored, so a job only
/// ever ends as completed.
enum ImportStatus {
	running,
	completed,
}

/// Category of a per-note import failure, for user-facing messages.
enum ImportFailureKind {
	/// The note belongs to a note type other than the mapped one.
	unsupportedNoteType,

	/// The note has fewer fields than the mapping reads.
	missingFields,

	/// Headword or meaning is blank, or a field exceeds its length limit.
	invalidContent,
}

/// Why one note could not be imported. [reason] is an English detail for
/// logs; the UI shows a localized text for [kind].
final class ImportError {
	const ImportError({required this.noteId, required this.kind, required this.reason});

	final int noteId;
	final ImportFailureKind kind;
	final String reason;
}

/// Outcome of an import. Counters are exact; [errors] keeps at most
/// [ImportJob.maxRecordedErrors] entries to bound memory for broken packages.
final class ImportReport {
	ImportReport({
		required this.imported,
		required this.skipped,
		required this.failed,
		required List<ImportError> errors,
	}) : errors = List<ImportError>.unmodifiable(errors) {
		if (imported < 0 || skipped < 0 || failed < 0) {
			throw ArgumentError('counters must not be negative');
		}
	}

	final int imported;
	final int skipped;
	final int failed;
	final List<ImportError> errors;

	/// total = imported + skipped + failed (OOA invariant holds by construction).
	int get total => imported + skipped + failed;
}

/// Progress of one `.apkg` import (E-05).
final class ImportJob extends AggregateRoot {
	ImportJob._({
		required this.id,
		required this.fileName,
		required this.targetDeckId,
		required this.duplicatePolicy,
	});

	factory ImportJob.start({
		required ImportJobId id,
		required String fileName,
		required DeckId targetDeckId,
		required DuplicatePolicy duplicatePolicy,
	}) =>
		ImportJob._(
			id: id,
			fileName: fileName,
			targetDeckId: targetDeckId,
			duplicatePolicy: duplicatePolicy,
		);

	static const int maxRecordedErrors = 200;

	final ImportJobId id;
	final String fileName;
	final DeckId targetDeckId;
	final DuplicatePolicy duplicatePolicy;

	ImportStatus _status = ImportStatus.running;
	int _imported = 0;
	int _skipped = 0;
	int _failed = 0;
	final List<ImportError> _errors = <ImportError>[];

	ImportStatus get status => _status;

	ImportReport get report => ImportReport(
		imported: _imported,
		skipped: _skipped,
		failed: _failed,
		errors: _errors,
	);

	void recordImported() {
		_ensureRunning();
		_imported++;
	}

	void recordSkipped() {
		_ensureRunning();
		_skipped++;
	}

	void recordFailed(int noteId, ImportFailureKind kind, String reason) {
		_ensureRunning();
		_failed++;
		if (_errors.length < maxRecordedErrors) {
			_errors.add(ImportError(noteId: noteId, kind: kind, reason: reason));
		}
	}

	/// Finishes the job and raises [ImportCompleted].
	ImportReport complete(DateTime now) {
		_ensureRunning();
		_status = ImportStatus.completed;
		final finalReport = report;
		addEvent(ImportCompleted(deckId: targetDeckId, report: finalReport, occurredAt: now));
		return finalReport;
	}


	void _ensureRunning() {
		if (_status != ImportStatus.running) {
			throw StateError('Import job ${id.value} is already $_status');
		}
	}
}
