/// Which Anki field feeds which WordContent property, for one note type (Q-H).
///
/// Invariants: indices are >= 0 and pairwise distinct.
final class FieldMapping {
	FieldMapping({
		required this.noteTypeName,
		required this.headwordIndex,
		required this.meaningIndex,
		this.partOfSpeechIndex,
		this.phoneticIndex,
		this.exampleIndex,
		this.audioIndex,
	}) {
		final used = usedIndices;
		if (used.any((index) => index < 0)) {
			throw ArgumentError('field indices must not be negative');
		}
		if (used.toSet().length != used.length) {
			throw ArgumentError('each field can be mapped to one property only');
		}
	}

	final String noteTypeName;
	final int headwordIndex;
	final int meaningIndex;
	final int? partOfSpeechIndex;
	final int? phoneticIndex;
	final int? exampleIndex;
	final int? audioIndex;

	List<int> get usedIndices => [
		headwordIndex,
		meaningIndex,
		for (final optional in [partOfSpeechIndex, phoneticIndex, exampleIndex, audioIndex])
			if (optional != null) optional,
	];

	/// Highest field index this mapping reads.
	int get maxIndex => usedIndices.reduce((a, b) => a > b ? a : b);

	/// Field-name synonyms (normalized: lower case, trimmed), most specific
	/// first. Covers English, Simplified and Traditional Chinese conventions
	/// seen in real decks (e.g. GRE: 单词/解释, TOEFL: word/definition,
	/// 7000: Front/Back).
	static const List<String> headwordNames = ['word', 'vocabulary', 'headword', 'term', '单词', '單詞', '单字', '單字', 'front', '正面'];
	static const List<String> meaningNames = [
		'definition', 'meaning', 'word_meaning', 'translation', '解释', '解釋', '释义', '釋義', '意思', '中文', '翻译', '翻譯', 'back', '背面',
	];
	static const List<String> partOfSpeechNames = ['pos', 'part of speech', 'partofspeech', '词性', '詞性'];
	static const List<String> phoneticNames = ['phonetic', 'phonetics', 'ipa', 'pronunciation', '音标', '音標'];
	static const List<String> exampleNames = ['example', 'example_en', 'examples', 'sentence', '例句'];
	static const List<String> audioNames = ['audio', 'sound', '发音', '發音', '音频', '音頻'];

	/// Suggests a mapping from field names. Falls back to the first two fields
	/// for headword and meaning. Returns null for note types with fewer than
	/// two fields.
	static FieldMapping? suggestFrom(String noteTypeName, List<String> fieldNames) {
		if (fieldNames.length < 2) {
			return null;
		}
		final normalized = fieldNames.map((name) => name.trim().toLowerCase()).toList();
		final taken = <int>{};

		final tokens = fieldNames.map(_tokensOf).toList();

		int? claim(int index) {
			taken.add(index);
			return index;
		}

		// 1. Exact name match, most specific synonym first.
		// 2. Token match for compound names such as "Word_Sound" or "EN_Sentence":
		//    a field qualifies if one of its tokens is a synonym; fields that also
		//    mention "sentence"/"example" rank last for non-example properties, so
		//    "Word_Sound" wins over "Sentence_Sound" for the word audio.
		int? pick(List<String> synonyms, {bool isExample = false}) {
			for (final synonym in synonyms) {
				final index = normalized.indexOf(synonym);
				if (index >= 0 && !taken.contains(index)) {
					return claim(index);
				}
			}
			int? fallback;
			for (var index = 0; index < fieldNames.length; index++) {
				if (taken.contains(index) || !tokens[index].any(synonyms.contains)) {
					continue;
				}
				final mentionsSentence = tokens[index].any(_sentenceTokens.contains);
				if (isExample || !mentionsSentence) {
					return claim(index);
				}
				fallback ??= index;
			}
			return fallback == null ? null : claim(fallback);
		}

		int firstFree() {
			final index = Iterable<int>.generate(fieldNames.length).firstWhere((i) => !taken.contains(i));
			taken.add(index);
			return index;
		}

		// Audio and example first: their compound names ("Word_Sound",
		// "EN_Sentence") also contain headword tokens such as "word".
		final audio = pick(audioNames);
		final example = pick(exampleNames, isExample: true);
		final headword = pick(headwordNames) ?? firstFree();
		final meaning = pick(meaningNames) ?? firstFree();
		return FieldMapping(
			noteTypeName: noteTypeName,
			headwordIndex: headword,
			meaningIndex: meaning,
			partOfSpeechIndex: pick(partOfSpeechNames),
			phoneticIndex: pick(phoneticNames),
			exampleIndex: example,
			audioIndex: audio,
		);
	}

	static const Set<String> _sentenceTokens = {'sentence', 'example', 'examples', '例句'};

	/// "EN_Sentence" -> {en, sentence}; "wordSound" -> {word, sound}.
	static Set<String> _tokensOf(String fieldName) => fieldName
		.replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
		.toLowerCase()
		.split(RegExp(r'[\s_\-./]+'))
		.where((token) => token.isNotEmpty)
		.toSet();
}
