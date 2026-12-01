import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/ports/anki_package_reader.dart';
import 'package:word_monster/application/ports/infrastructure_exception.dart';
import 'package:word_monster/infrastructure/anki/apkg_archive_reader.dart';

import '../../helpers/apkg_builder.dart';

void main() {
	late Directory workDir;
	late ApkgBuilder builder;
	late ApkgArchiveReader reader;

	setUp(() async {
		workDir = await Directory.systemTemp.createTemp('word_monster_reader_');
		builder = ApkgBuilder(workDir);
		reader = ApkgArchiveReader(tempRootPath: workDir.path);
	});

	tearDown(() => workDir.delete(recursive: true));

	Future<AnkiPackage> readBuilt(File file) async {
		final package = await reader.read(file.path);
		addTearDown(package.dispose);
		return package;
	}

	group('reading valid packages', () {
		test('returns notes, note types sorted by size, and the main deck name', () async {
			// Arrange
			final file = await builder.build(
				noteTypes: const {
					'Basic': ['Front', 'Back'],
					'Vocab': ['word', 'definition', 'audio'],
					'Unused': ['A', 'B'],
				},
				notes: const [
					TestNote(1, 'Basic', ['cat', '貓']),
					TestNote(2, 'Vocab', ['dog', '狗', '[sound:dog.mp3]']),
					TestNote(3, 'Vocab', ['fox', '狐狸', '']),
				],
				deckName: 'English::Animals',
			);

			// Act
			final package = await readBuilt(file);

			// Assert
			expect(package.deckName, 'English / Animals');
			expect(package.notes, hasLength(3));
			expect(package.noteTypes.map((t) => t.name), ['Vocab', 'Basic']);
			expect(package.noteTypes.first.fieldNames, ['word', 'definition', 'audio']);
			final dog = package.notes.firstWhere((n) => n.noteId == 2);
			expect(dog.fieldValues, ['dog', '狗', '[sound:dog.mp3]']);
		});

		test('prefers collection.anki21 and reads it like anki2', () async {
			// Arrange
			final file = await builder.build(
				collectionEntry: 'collection.anki21',
				notes: const [TestNote(1, 'Basic', ['cat', '貓', ''])],
			);

			// Act
			final package = await readBuilt(file);

			// Assert
			expect(package.notes.single.fieldValues.first, 'cat');
		});

		test('extracts referenced media and returns null for unknown files', () async {
			// Arrange
			final file = await builder.build(
				notes: const [TestNote(1, 'Basic', ['cat', '貓', '[sound:cat.mp3]'])],
				media: {'cat.mp3': List<int>.filled(2048, 7)},
			);
			final package = await readBuilt(file);

			// Act
			final path = await package.extractMedia('cat.mp3');
			final missing = await package.extractMedia('missing.mp3');

			// Assert
			expect(File(path!).lengthSync(), 2048);
			expect(missing, isNull);
		});

		test('treats a broken media index as "no media" instead of failing', () async {
			// Arrange
			await builder.build(notes: const [TestNote(1, 'Basic', ['cat', '貓', ''])]);
			final broken = await builder.zip({
				'collection.anki2': builder.lastCollectionBytes!,
				'media': 'not json'.codeUnits,
			});

			// Act
			final package = await readBuilt(broken);

			// Assert
			expect(package.notes, hasLength(1));
			expect(await package.extractMedia('cat.mp3'), isNull);
		});

		test('dispose deletes temporary files', () async {
			// Arrange
			final file = await builder.build(notes: const [TestNote(1, 'Basic', ['cat', '貓', ''])]);
			final package = await reader.read(file.path);
			final tempDirsBefore = workDir.listSync().whereType<Directory>().length;

			// Act
			await package.dispose();

			// Assert
			expect(workDir.listSync().whereType<Directory>().length, tempDirsBefore - 1);
		});
	});

	group('rejecting invalid or hostile packages', () {
		test('rejects a missing file and a non-zip file', () async {
			// Arrange
			final notZip = File('${workDir.path}/fake.apkg')..writeAsStringSync('hello');

			// Act & Assert
			await expectLater(reader.read('${workDir.path}/nope.apkg'), throwsA(isA<InvalidPackageException>()));
			await expectLater(reader.read(notZip.path), throwsA(isA<InvalidPackageException>()));
		});

		test('rejects path traversal entry names (zip slip)', () async {
			// Arrange
			final file = await builder.build(extraEntries: {'../evil.sh': 'rm -rf /'.codeUnits});

			// Act & Assert
			await expectLater(reader.read(file.path), throwsA(isA<InvalidPackageException>()));
			expect(File('${workDir.parent.path}/evil.sh').existsSync(), isFalse);
		});

		test('rejects a package without a collection', () async {
			// Arrange
			final file = await builder.build(includeCollection: false);

			// Act & Assert
			await expectLater(reader.read(file.path), throwsA(isA<InvalidPackageException>()));
		});

		test('rejects the Anki 2.1.50+ format with a re-export hint', () async {
			// Arrange
			final file = await builder.build(extraEntries: {'collection.anki21b': [1, 2, 3]});

			// Act & Assert
			await expectLater(
				reader.read(file.path),
				throwsA(isA<UnsupportedPackageVersionException>()
					.having((e) => e.message, 'message', contains('Support older Anki versions'))),
			);
		});

		test('rejects a newer collection schema without JSON note types', () async {
			// Arrange
			final file = await builder.build(modelsJsonOverride: '{}');

			// Act & Assert
			await expectLater(reader.read(file.path), throwsA(isA<UnsupportedPackageVersionException>()));
		});

		test('rejects a collection that is not a SQLite database', () async {
			// Arrange
			final file = await builder.zip({'collection.anki2': 'garbage'.codeUnits, 'media': '{}'.codeUnits});

			// Act & Assert
			await expectLater(reader.read(file.path), throwsA(isA<InvalidPackageException>()));
		});

		test('rejects a collection larger than the limit', () async {
			// Arrange
			final file = await builder.build(notes: const [TestNote(1, 'Basic', ['cat', '貓', ''])]);
			final strict = ApkgArchiveReader(tempRootPath: workDir.path, limits: const ApkgLimits(maxCollectionBytes: 1024));

			// Act & Assert
			await expectLater(strict.read(file.path), throwsA(isA<PackageTooLargeException>()));
		});

		test('skips (does not extract) media larger than the limit', () async {
			// Arrange
			final file = await builder.build(
				notes: const [TestNote(1, 'Basic', ['cat', '貓', '[sound:cat.mp3]'])],
				media: {'cat.mp3': List<int>.filled(4096, 1)},
			);
			final strict = ApkgArchiveReader(tempRootPath: workDir.path, limits: const ApkgLimits(maxMediaFileBytes: 1024));
			final package = await strict.read(file.path);
			addTearDown(package.dispose);

			// Act
			final path = await package.extractMedia('cat.mp3');

			// Assert
			expect(path, isNull);
		});

		test('leaves no temporary files behind after a rejected package', () async {
			// Arrange
			final file = await builder.zip({'collection.anki2': 'garbage'.codeUnits});

			// Act
			await expectLater(reader.read(file.path), throwsA(isA<InvalidPackageException>()));

			// Assert
			expect(workDir.listSync().whereType<Directory>(), isEmpty);
		});
	});

	group('SizeLimitedFileOutput (zip bomb guard)', () {
		test('aborts once more bytes than allowed are written', () {
			// Arrange
			final output = SizeLimitedFileOutput('${workDir.path}/out.bin', maxBytes: 10);
			addTearDown(output.closeSync);

			// Act & Assert
			output.writeBytes(List<int>.filled(10, 0));
			expect(() => output.writeBytes(List<int>.filled(1, 0)), throwsA(isA<PackageTooLargeException>()));
		});
	});
}

