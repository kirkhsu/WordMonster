/// Picks the part of a card's example sentence that an English
/// text-to-speech voice can read (FR-12, OOD C-57).
///
/// Imported example fields often mix the English sentence with its Chinese
/// translation and study notes, e.g.
/// `【例】Do not abandon yourself to drinking 不要沉溺于饮酒.【记】a+band乐队+on`.
/// An English voice would spell out or skip the Chinese, so:
/// - text without CJK characters is read as a whole;
/// - otherwise the text is cut at every CJK run and only the pieces with at
///   least [minWordsPerPiece] English words are kept
///   (`Do not abandon yourself to drinking.`); pieces with `=` are study
///   notation (`glimmer: dazzle = murmur: resound`), not sentences, and are
///   dropped.
/// The result is capped at [maxLength] characters.
abstract final class SpeakableText {
	static const int minWordsPerPiece = 3;
	static const int maxLength = 300;

	static final RegExp _latinWord = RegExp(r"[A-Za-z]+(?:['’\-][A-Za-z]+)*");

	/// CJK punctuation, kana, ideographs and full-width forms (【】，。（）).
	static final RegExp _cjkRun = RegExp(r'[　-ヿ㐀-䶿一-鿿豈-﫿＀-￯]+');
	static final RegExp _whitespace = RegExp(r'\s+');
	static final RegExp _leadingNoise = RegExp(r'''^[^A-Za-z0-9"'“‘(]+''');
	static final RegExp _trailingNoise = RegExp(r'[\s,;:/+=\-–—(]+$');
	static final RegExp _sentenceEnd = RegExp(r'''[.!?]["'”’)]?$''');

	/// The English to read aloud, or null when [text] has none.
	static String? example(String? text) {
		if (text == null) {
			return null;
		}
		final normalized = text.replaceAll(_whitespace, ' ').trim();
		if (!_latinWord.hasMatch(normalized)) {
			return null;
		}
		if (!_cjkRun.hasMatch(normalized)) {
			return _limit(normalized);
		}
		final pieces = [
			for (final raw in normalized.split(_cjkRun))
				if (_clean(raw) case final piece when _isSentence(piece)) _terminate(piece),
		];
		return pieces.isEmpty ? null : _limit(pieces.join(' '));
	}

	static bool _isSentence(String piece) => !piece.contains('=') && _latinWord.allMatches(piece).length >= minWordsPerPiece;

	static String _clean(String piece) => piece.replaceFirst(_leadingNoise, '').replaceFirst(_trailingNoise, '').trim();

	/// Ends each piece with a full stop so the voice pauses between pieces.
	static String _terminate(String piece) => _sentenceEnd.hasMatch(piece) ? piece : '$piece.';

	/// Cuts at the last sentence end that fits, else at the last space.
	static String _limit(String text) {
		if (text.length <= maxLength) {
			return text;
		}
		final head = text.substring(0, maxLength);
		final sentenceEnd = head.lastIndexOf(RegExp(r'[.!?]\s'));
		if (sentenceEnd > 0) {
			return head.substring(0, sentenceEnd + 1);
		}
		final space = head.lastIndexOf(' ');
		return space > 0 ? head.substring(0, space) : head;
	}
}
