import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/import/anki_note_mapper.dart';
import 'package:word_monster/application/import/field_mapping.dart';
import 'package:word_monster/application/ports/anki_package_reader.dart';
import 'package:word_monster/domain/domain.dart' show ImportFailureKind;

void main() {
	const mapper = AnkiNoteMapper();
	final mapping = FieldMapping(
		noteTypeName: 'Vocab',
		headwordIndex: 0,
		meaningIndex: 1,
		phoneticIndex: 2,
		audioIndex: 3,
	);

	AnkiNote note(List<String> values, {String type = 'Vocab'}) => AnkiNote(
		noteId: 1,
		noteTypeName: type,
		fieldNames: const ['word', 'meaning', 'ipa', 'audio'],
		fieldValues: values,
	);

	group('AnkiNoteMapper.map', () {
		test('maps fields and extracts the audio file name', () {
			// Arrange
			final input = note(['<b>abandon</b>', 'v./n.放弃；放纵', "[ə'bændən]", '[sound:abandon.mp3]']);

			// Act
			final result = mapper.map(input, mapping);

			// Assert
			expect(result.isSuccess, isTrue);
			expect(result.content!.headword, 'abandon');
			expect(result.content!.meaningZh, 'v./n.放弃；放纵');
			expect(result.content!.phonetic, "[ə'bændən]");
			expect(result.audioFileName, 'abandon.mp3');
		});

		test('fails for another note type', () {
			// Arrange & Act
			final result = mapper.map(note(['a', 'b', 'c', 'd'], type: 'Other'), mapping);

			// Assert
			expect(result.isSuccess, isFalse);
			expect(result.failureKind, ImportFailureKind.unsupportedNoteType);
		});

		test('fails when the note has fewer fields than the mapping', () {
			// Arrange & Act
			final result = mapper.map(note(['a', 'b']), mapping);

			// Assert
			expect(result.failureKind, ImportFailureKind.missingFields);
		});

		test('fails when the meaning is empty after removing markup', () {
			// Arrange & Act
			final result = mapper.map(note(['extort', '<div><br></div>', '', '']), mapping);

			// Assert
			expect(result.failureKind, ImportFailureKind.invalidContent);
			expect(result.failureReason, 'meaningZh must not be blank');
		});

		test('returns no audio when the audio field has no sound tag', () {
			// Arrange & Act
			final result = mapper.map(note(['cat', '貓', '', '<img src="cat.jpg">']), mapping);

			// Assert
			expect(result.isSuccess, isTrue);
			expect(result.audioFileName, isNull);
		});
	});

	group('AnkiNoteMapper.sanitizeHtml', () {
		test('removes scripts, styles, tags and sound tags', () {
			// Arrange
			const raw = '<script>alert("x")</script><style>b{}</style><b>bold</b> [sound:a.mp3]<img src=x onerror=alert(1)>';

			// Act
			final text = AnkiNoteMapper.sanitizeHtml(raw);

			// Assert
			expect(text, 'bold');
		});

		test('turns line-break tags into new lines and normalizes spaces', () {
			// Arrange
			const raw = 'line&nbsp;one<br />  line   two</div><div>three';

			// Act
			final multiLine = AnkiNoteMapper.sanitizeHtml(raw);
			final singleLine = AnkiNoteMapper.sanitizeHtml(raw, singleLine: true);

			// Assert
			expect(multiLine, 'line one\nline two\nthree');
			expect(singleLine, 'line one line two three');
		});

		test('decodes named and numeric entities but keeps decoded markup as text', () {
			// Arrange
			const raw = 'a &amp; b &lt;script&gt; &#26085; &#x672C; &bogus; &#xD800;';

			// Act
			final text = AnkiNoteMapper.sanitizeHtml(raw);

			// Assert
			expect(text, 'a & b <script> 日 本 &bogus; &#xD800;');
		});
	});

	group('AnkiNoteMapper.extractSoundRef', () {
		test('returns the first sound file name, trimmed', () {
			// Arrange & Act & Assert
			expect(AnkiNoteMapper.extractSoundRef(' [sound:sapi5js-1.mp3] [sound:b.mp3]'), 'sapi5js-1.mp3');
			expect(AnkiNoteMapper.extractSoundRef('no audio'), isNull);
			expect(AnkiNoteMapper.extractSoundRef('[sound: ]'), isNull);
		});
	});
}
