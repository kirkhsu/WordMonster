import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

void main() {
	ImportJob newJob() => ImportJob.start(
		id: const ImportJobId('job'),
		fileName: 'GRE.apkg',
		targetDeckId: const DeckId('deck'),
		duplicatePolicy: DuplicatePolicy.skip,
	);

	group('ImportJob', () {
		test('counts outcomes and raises ImportCompleted with the final report', () {
			// Arrange
			final job = newJob();
			final now = DateTime(2026, 12, 1, 10);

			// Act
			job
				..recordImported()
				..recordImported()
				..recordSkipped()
				..recordFailed(42, ImportFailureKind.invalidContent, 'meaningZh must not be blank');
			final report = job.complete(now);

			// Assert
			expect(report.imported, 2);
			expect(report.skipped, 1);
			expect(report.failed, 1);
			expect(report.total, 4);
			expect(report.errors.single.noteId, 42);
			expect(report.errors.single.kind, ImportFailureKind.invalidContent);
			expect(job.status, ImportStatus.completed);
			final event = job.pullDomainEvents().single as ImportCompleted;
			expect(event.deckId, const DeckId('deck'));
			expect(event.report.total, 4);
		});

		test('keeps exact failure counts but caps recorded errors', () {
			// Arrange
			final job = newJob();

			// Act
			for (var i = 0; i < ImportJob.maxRecordedErrors + 50; i++) {
				job.recordFailed(i, ImportFailureKind.missingFields, 'bad');
			}

			// Assert
			expect(job.report.failed, ImportJob.maxRecordedErrors + 50);
			expect(job.report.errors, hasLength(ImportJob.maxRecordedErrors));
		});

		test('rejects changes after completion', () {
			// Arrange
			final completed = newJob()..complete(DateTime(2026));

			// Act & Assert
			expect(completed.recordImported, throwsStateError);
			expect(() => completed.complete(DateTime(2026)), throwsStateError);
		});
	});

	group('WordContent duplicate key', () {
		test('is case-insensitive and ignores surrounding spaces', () {
			// Arrange & Act & Assert
			expect(WordContent(headword: ' Abandon ', meaningZh: 'x').headwordKey, 'abandon');
			expect(WordContent.normalizeHeadwordKey('ABANDON '), 'abandon');
		});
	});
}
