import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:word_monster/app/di/service_locator.dart';
import 'package:word_monster/application/deck/deck_service.dart';
import 'package:word_monster/application/import/import_deck_service.dart';
import 'package:word_monster/application/ports/infrastructure_exception.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/presentation/common/error_reporter.dart';
import 'package:word_monster/presentation/import/import_cubit.dart';

import 'app_harness.dart';

void main() {
	late List<LogRecord> records;

	setUp(() {
		records = <LogRecord>[];
		Logger.root.level = Level.ALL;
		final subscription = Logger.root.onRecord.listen(records.add);
		addTearDown(subscription.cancel);
	});

	group('reportError', () {
		test('logs the app\'s own exception messages with the stack trace', () {
			// Arrange
			final stackTrace = StackTrace.current;

			// Act
			reportError('StudyBloc._onRated', const StorageFullException('Database is full during insert'), stackTrace);

			// Assert
			final record = records.single;
			expect(record.level, Level.SEVERE);
			expect(record.message, 'StudyBloc._onRated failed: StorageFullException: Database is full during insert');
			expect(record.stackTrace, same(stackTrace));
		});

		test('logs only the type of foreign errors, never their message', () {
			// Arrange: platform errors may carry paths with the OS user name
			const error = FileSystemException('Cannot open file', '/home/alice/secret/word_monster.db');

			// Act
			reportError('DeckListCubit.load', error, StackTrace.current);

			// Assert
			expect(records.single.message, 'DeckListCubit.load failed: FileSystemException');
			expect(records.single.message, isNot(contains('alice')));
		});

		test('describes domain exceptions with their English message', () {
			// Arrange & Act & Assert
			expect(describeError(const DeckNotFoundException('Deck x not found')), 'DeckNotFoundException: Deck x not found');
			expect(describeError(StateError('internal detail')), 'StateError');
		});
	});

	test('a failing import is logged at the UI boundary', () async {
		// Arrange
		final picker = FakeFilePicker();
		final workDir = await setUpApp(picker: picker);
		picker.path = (File('${workDir.path}/broken.apkg')..writeAsStringSync('not a zip')).path;
		final cubit = ImportCubit(service: locator<ImportDeckService>(), picker: picker, decks: locator<DeckService>());
		addTearDown(cubit.close);

		// Act
		await cubit.pickAndPreview();

		// Assert
		expect(cubit.state, isA<ImportFailure>());
		expect(
			records.map((r) => r.message),
			contains(startsWith('ImportCubit.pickAndPreview failed: InvalidPackageException: ')),
		);
	});
}
