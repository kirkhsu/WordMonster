import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/pronunciation/speakable_text.dart';

void main() {
	group('SpeakableText.example (FR-12)', () {
		test('reads English-only text as a whole, whitespace collapsed', () {
			// Arrange
			const text = '  This constant reshaping and recreation\nis the essence of folk music.  ';

			// Act
			final result = SpeakableText.example(text);

			// Assert
			expect(result, 'This constant reshaping and recreation is the essence of folk music.');
		});

		test('drops the Chinese translation that follows the sentence', () {
			// Arrange: TOEFL deck style
			const text = 'Pastel colors are always restful to our eyes. 柔和色總能讓我們的眼睛得到休息。';

			// Act
			final result = SpeakableText.example(text);

			// Assert
			expect(result, 'Pastel colors are always restful to our eyes.');
		});

		test('keeps only English pieces with enough words from mixed study notes', () {
			// Arrange: GRE deck style, sentences and notes mixed with Chinese
			const text = 'vt. /n. 放弃, 遗弃 = forsake; 放纵【例】Do not abandon yourself to drinking 不要沉溺于饮酒.'
				'【记】a+band乐队+on, 一个乐队在舞台上.';

			// Act
			final result = SpeakableText.example(text);

			// Assert
			expect(result, 'Do not abandon yourself to drinking.');
		});

		test('joins several English sentences, each ending with a full stop', () {
			// Arrange
			const text = '【例】abate a tax 减税The medicine abated her pain 这种药减轻了她的痛苦.';

			// Act
			final result = SpeakableText.example(text);

			// Assert
			expect(result, 'abate a tax. The medicine abated her pain.');
		});

		test('returns null when there is nothing English to read', () {
			// Act & Assert
			expect(SpeakableText.example(null), isNull);
			expect(SpeakableText.example('   '), isNull);
			expect(SpeakableText.example('他放棄了。'), isNull);
			expect(SpeakableText.example('无'), isNull);
			// English words exist, but no piece is long enough to be a sentence.
			expect(SpeakableText.example('= forsake; 放纵 ab 否定 + band 带子'), isNull);
			// Analogy / synonym notation is not a sentence.
			expect(SpeakableText.example('v. 发出巨响【类】glimmer: dazzle = murmur: resound 发微光和发强光'), isNull);
		});

		test('caps long text at a sentence end, else at a word boundary', () {
			// Arrange
			final sentences = List.filled(20, 'The monster ate the word.').join(' ');
			final words = List.filled(80, 'monster').join(' ');

			// Act
			final cutAtSentence = SpeakableText.example(sentences)!;
			final cutAtWord = SpeakableText.example(words)!;

			// Assert
			expect(cutAtSentence.length, lessThanOrEqualTo(SpeakableText.maxLength));
			expect(cutAtSentence, endsWith('word.'));
			expect(cutAtWord.length, lessThanOrEqualTo(SpeakableText.maxLength));
			expect(cutAtWord, endsWith('monster'));
		});
	});
}
