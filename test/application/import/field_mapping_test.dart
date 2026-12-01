import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/import/field_mapping.dart';

void main() {
	group('FieldMapping.suggestFrom', () {
		test('maps Simplified Chinese field names (GRE deck)', () {
			// Arrange
			const fields = ['单词', '音标', '解释', '红宝书', '字源', '不择手段背单词', '趣味全助记', 'Audio'];

			// Act
			final mapping = FieldMapping.suggestFrom('红宝书', fields)!;

			// Assert
			expect(mapping.headwordIndex, 0);
			expect(mapping.phoneticIndex, 1);
			expect(mapping.meaningIndex, 2);
			expect(mapping.audioIndex, 7);
			expect(mapping.partOfSpeechIndex, isNull);
			expect(mapping.exampleIndex, isNull);
		});

		test('maps English field names (TOEFL deck)', () {
			// Arrange
			const fields = ['word', 'pos', 'audio', 'definition', 'example_en', 'example_zh', 'note'];

			// Act
			final mapping = FieldMapping.suggestFrom('TOEFL', fields)!;

			// Assert
			expect(mapping.headwordIndex, 0);
			expect(mapping.partOfSpeechIndex, 1);
			expect(mapping.audioIndex, 2);
			expect(mapping.meaningIndex, 3);
			expect(mapping.exampleIndex, 4);
		});

		test('prefers specific names over Front/Back and maps Traditional Chinese (7000 deck)', () {
			// Arrange
			const fields = ['Front', 'Back', 'vacabulary', '詞性', 'example', 'sound', 'memo'];

			// Act
			final mapping = FieldMapping.suggestFrom('Basic-基本 多詞性', fields)!;

			// Assert
			expect(mapping.headwordIndex, 0);
			expect(mapping.meaningIndex, 1);
			expect(mapping.partOfSpeechIndex, 3);
			expect(mapping.exampleIndex, 4);
			expect(mapping.audioIndex, 5);
		});

		test('matches compound names and prefers word audio over sentence audio (LiuYi decks)', () {
			// Arrange
			const fields = ['Word', 'Word_Meaning', 'Word_Sound', 'EN_Sentence', 'CN_Sentence', 'Sentence_Sound'];

			// Act
			final mapping = FieldMapping.suggestFrom('LiYi_Word', fields)!;

			// Assert
			expect(mapping.headwordIndex, 0);
			expect(mapping.meaningIndex, 1);
			expect(mapping.audioIndex, 2);
			expect(mapping.exampleIndex, 3);
		});

		test('falls back to sentence audio when it is the only audio field', () {
			// Arrange & Act
			final mapping = FieldMapping.suggestFrom('X', const ['Front', 'Back', 'SentenceSound'])!;

			// Assert
			expect(mapping.audioIndex, 2);
			expect(mapping.exampleIndex, isNull);
		});

		test('falls back to the first two fields for unknown names', () {
			// Arrange & Act
			final mapping = FieldMapping.suggestFrom('Custom', const ['Q', 'A', 'Extra'])!;

			// Assert
			expect(mapping.headwordIndex, 0);
			expect(mapping.meaningIndex, 1);
			expect(mapping.audioIndex, isNull);
		});

		test('returns null when a note type has fewer than two fields', () {
			// Arrange & Act & Assert
			expect(FieldMapping.suggestFrom('Single', const ['Only']), isNull);
		});
	});

	group('FieldMapping invariants', () {
		test('rejects the same field mapped twice and negative indices', () {
			// Arrange & Act & Assert
			expect(() => FieldMapping(noteTypeName: 'X', headwordIndex: 0, meaningIndex: 0), throwsArgumentError);
			expect(
				() => FieldMapping(noteTypeName: 'X', headwordIndex: 0, meaningIndex: 1, audioIndex: 1),
				throwsArgumentError,
			);
			expect(() => FieldMapping(noteTypeName: 'X', headwordIndex: -1, meaningIndex: 1), throwsArgumentError);
		});

		test('maxIndex covers optional fields', () {
			// Arrange & Act
			final mapping = FieldMapping(noteTypeName: 'X', headwordIndex: 0, meaningIndex: 1, audioIndex: 6);

			// Assert
			expect(mapping.maxIndex, 6);
		});
	});
}
