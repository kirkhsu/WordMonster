import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';

void main() {
	group('WordContent', () {
		test('trims text and keeps provided values', () {
			// Arrange & Act
			final content = WordContent(
				headword: '  monster ',
				meaningZh: ' 怪獸 ',
				partOfSpeech: 'n.',
				phonetic: '/ˈmɒnstə/',
				exampleSentence: 'A monster appeared.',
				audioRef: const AudioRef('audio/monster.mp3'),
			);

			// Assert
			expect(content.headword, 'monster');
			expect(content.meaningZh, '怪獸');
			expect(content.partOfSpeech, 'n.');
			expect(content.audioRef, const AudioRef('audio/monster.mp3'));
		});

		test('normalizes blank optional fields to null', () {
			// Arrange & Act
			final content = WordContent(
				headword: 'monster',
				meaningZh: '怪獸',
				partOfSpeech: '   ',
				exampleSentence: '',
			);

			// Assert
			expect(content.partOfSpeech, isNull);
			expect(content.exampleSentence, isNull);
		});

		test('rejects a blank headword', () {
			// Arrange
			WordContent create() => WordContent(headword: '   ', meaningZh: '怪獸');

			// Act & Assert
			expect(create, throwsA(isA<InvalidWordContentException>()));
		});

		test('rejects a blank meaning', () {
			// Arrange
			WordContent create() => WordContent(headword: 'monster', meaningZh: '');

			// Act & Assert
			expect(create, throwsA(isA<InvalidWordContentException>()));
		});

		test('rejects a headword longer than the limit', () {
			// Arrange
			final longHeadword = 'a' * (WordContent.maxHeadwordLength + 1);
			WordContent create() => WordContent(headword: longHeadword, meaningZh: '怪獸');

			// Act & Assert
			expect(create, throwsA(isA<InvalidWordContentException>()));
		});

		test('has value equality', () {
			// Arrange
			final a = WordContent(headword: 'monster', meaningZh: '怪獸');
			final b = WordContent(headword: ' monster', meaningZh: '怪獸 ');

			// Act & Assert
			expect(a, b);
			expect(a.hashCode, b.hashCode);
		});
	});
}
