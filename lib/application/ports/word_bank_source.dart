/// One word of a built-in deck.
final class WordBankEntry {
	const WordBankEntry({
		required this.headword,
		required this.meaningZh,
		this.partOfSpeech,
		this.phonetic,
		this.exampleSentence,
	});

	final String headword;
	final String meaningZh;
	final String? partOfSpeech;
	final String? phonetic;
	final String? exampleSentence;
}

/// A built-in deck shipped with the app (FR-15). [key] identifies the deck
/// across app versions; bump [version] whenever its words change.
final class WordBankDeck {
	WordBankDeck({required this.key, required this.name, required this.version, required List<WordBankEntry> entries})
		: entries = List<WordBankEntry>.unmodifiable(entries) {
		if (!keyPattern.hasMatch(key)) {
			throw ArgumentError.value(key, 'key', 'must match ${keyPattern.pattern}');
		}
		if (version.trim().isEmpty) {
			throw ArgumentError.value(version, 'version', 'must not be blank');
		}
	}

	static final RegExp keyPattern = RegExp(r'^[a-z0-9_]{1,32}$');

	final String key;
	final String name;
	final String version;
	final List<WordBankEntry> entries;
}

/// Source of the bundled word lists (assets in production).
abstract interface class WordBankSource {
	/// Throws FormatException for malformed data.
	Future<List<WordBankDeck>> loadDecks();
}
