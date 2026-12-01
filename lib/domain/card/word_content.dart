import '../shared/domain_exception.dart';
import '../shared/ids.dart';

/// Immutable vocabulary content of a card.
///
/// Invariants: [headword] and [meaningZh] are non-blank; every text field is
/// trimmed and length-limited (protects storage and UI from oversized imports);
/// blank optional fields are normalized to null.
final class WordContent {
	const WordContent._({
		required this.headword,
		required this.meaningZh,
		required this.partOfSpeech,
		required this.phonetic,
		required this.exampleSentence,
		required this.audioRef,
	});

	/// Throws [InvalidWordContentException] when an invariant is violated.
	factory WordContent({
		required String headword,
		required String meaningZh,
		String? partOfSpeech,
		String? phonetic,
		String? exampleSentence,
		AudioRef? audioRef,
	}) {
		return WordContent._(
			headword: _required('headword', headword, maxHeadwordLength),
			meaningZh: _required('meaningZh', meaningZh, maxTextLength),
			partOfSpeech: _optional('partOfSpeech', partOfSpeech, maxShortTextLength),
			phonetic: _optional('phonetic', phonetic, maxShortTextLength),
			exampleSentence: _optional('exampleSentence', exampleSentence, maxTextLength),
			audioRef: audioRef,
		);
	}

	static const int maxHeadwordLength = 100;
	static const int maxShortTextLength = 100;
	static const int maxTextLength = 2000;

	final String headword;
	final String meaningZh;
	final String? partOfSpeech;
	final String? phonetic;
	final String? exampleSentence;
	final AudioRef? audioRef;

	/// Case-insensitive identity of a headword within a deck (BR-10 duplicates).
	String get headwordKey => normalizeHeadwordKey(headword);

	static String normalizeHeadwordKey(String headword) => headword.trim().toLowerCase();

	/// Same content with a different audio reference.
	WordContent withAudioRef(AudioRef? audioRef) => WordContent._(
		headword: headword,
		meaningZh: meaningZh,
		partOfSpeech: partOfSpeech,
		phonetic: phonetic,
		exampleSentence: exampleSentence,
		audioRef: audioRef,
	);

	static String _required(String field, String value, int maxLength) {
		final trimmed = value.trim();
		if (trimmed.isEmpty) {
			throw InvalidWordContentException('$field must not be blank');
		}
		_checkLength(field, trimmed, maxLength);
		return trimmed;
	}

	static String? _optional(String field, String? value, int maxLength) {
		final trimmed = value?.trim();
		if (trimmed == null || trimmed.isEmpty) {
			return null;
		}
		_checkLength(field, trimmed, maxLength);
		return trimmed;
	}

	static void _checkLength(String field, String value, int maxLength) {
		if (value.length > maxLength) {
			throw InvalidWordContentException('$field exceeds $maxLength characters');
		}
	}

	@override
	bool operator ==(Object other) =>
		other is WordContent &&
		other.headword == headword &&
		other.meaningZh == meaningZh &&
		other.partOfSpeech == partOfSpeech &&
		other.phonetic == phonetic &&
		other.exampleSentence == exampleSentence &&
		other.audioRef == audioRef;

	@override
	int get hashCode =>
		Object.hash(headword, meaningZh, partOfSpeech, phonetic, exampleSentence, audioRef);
}
