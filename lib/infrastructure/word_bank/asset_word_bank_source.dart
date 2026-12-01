import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../application/ports/word_bank_source.dart';

/// Reads built-in decks from `assets/word_bank/` (FR-15).
///
/// `index.json` lists deck files: `{"decks": ["assets/word_bank/<key>.json"]}`.
/// Each deck file: `{"key", "name", "version", "license", "source",
/// "words": [{"headword", "meaningZh", "partOfSpeech"?, "phonetic"?,
/// "exampleSentence"?}]}`. `license` and `source` are required so no word
/// list ships without a recorded licence.
final class AssetWordBankSource implements WordBankSource {
	AssetWordBankSource({Future<String> Function(String path)? loadString})
		: _loadString = loadString ?? rootBundle.loadString;

	static const String indexPath = 'assets/word_bank/index.json';
	static const String _folder = 'assets/word_bank/';

	final Future<String> Function(String path) _loadString;

	@override
	Future<List<WordBankDeck>> loadDecks() async {
		final index = jsonDecode(await _loadString(indexPath));
		final files = index is Map<String, dynamic> ? index['decks'] : null;
		if (files is! List<dynamic>) {
			throw const FormatException('word bank index must contain a "decks" list');
		}
		return [
			for (final file in files)
				if (file is String && file.startsWith(_folder) && !file.contains('..'))
					parseDeck(await _loadString(file))
				else
					throw FormatException('Invalid deck path in word bank index: $file'),
		];
	}

	static WordBankDeck parseDeck(String json) {
		final data = jsonDecode(json);
		if (data is! Map<String, dynamic>) {
			throw const FormatException('word bank deck must be an object');
		}
		String text(String field) {
			final value = data[field];
			if (value is! String || value.trim().isEmpty) {
				throw FormatException('word bank deck is missing "$field"');
			}
			return value;
		}

		text('license');
		text('source');
		final words = data['words'];
		if (words is! List<dynamic>) {
			throw const FormatException('word bank deck must contain a "words" list');
		}
		String? optional(Map<String, dynamic> word, String field) => word[field] is String ? word[field] as String : null;
		return WordBankDeck(
			key: text('key'),
			name: text('name'),
			version: text('version'),
			entries: [
				for (final word in words.whereType<Map<String, dynamic>>())
					WordBankEntry(
						headword: optional(word, 'headword') ?? '',
						meaningZh: optional(word, 'meaningZh') ?? '',
						partOfSpeech: optional(word, 'partOfSpeech'),
						phonetic: optional(word, 'phonetic'),
						exampleSentence: optional(word, 'exampleSentence'),
					),
			],
		);
	}
}
