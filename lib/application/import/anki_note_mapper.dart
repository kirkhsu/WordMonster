import '../../domain/domain.dart';
import '../ports/anki_package_reader.dart';
import 'field_mapping.dart';

/// Result of mapping one note: content plus the referenced audio file name,
/// or a failure reason for the import report.
final class NoteMappingResult {
	const NoteMappingResult.success(WordContent this.content, {this.audioFileName})
		: failureKind = null,
			failureReason = null;

	const NoteMappingResult.failure(ImportFailureKind this.failureKind, String this.failureReason)
		: content = null,
			audioFileName = null;

	final WordContent? content;
	final String? audioFileName;
	final ImportFailureKind? failureKind;
	final String? failureReason;

	bool get isSuccess => content != null;
}

/// Anti-corruption mapper: turns raw Anki fields (HTML, entities, sound tags)
/// into clean WordContent. The app renders plain text only, so stripping
/// markup is sufficient to neutralize scripts from untrusted decks.
final class AnkiNoteMapper {
	const AnkiNoteMapper();

	NoteMappingResult map(AnkiNote note, FieldMapping mapping) {
		if (note.noteTypeName != mapping.noteTypeName) {
			return const NoteMappingResult.failure(ImportFailureKind.unsupportedNoteType, 'Unsupported note type');
		}
		if (mapping.maxIndex >= note.fieldValues.length) {
			return const NoteMappingResult.failure(
				ImportFailureKind.missingFields,
				'Note has fewer fields than the mapping expects',
			);
		}

		String? field(int? index, {bool singleLine = false}) =>
			index == null ? null : sanitizeHtml(note.fieldValues[index], singleLine: singleLine);

		final WordContent content;
		try {
			content = WordContent(
				headword: field(mapping.headwordIndex, singleLine: true)!,
				meaningZh: field(mapping.meaningIndex)!,
				partOfSpeech: field(mapping.partOfSpeechIndex, singleLine: true),
				phonetic: field(mapping.phoneticIndex, singleLine: true),
				exampleSentence: field(mapping.exampleIndex),
			);
		} on InvalidWordContentException catch (error) {
			return NoteMappingResult.failure(ImportFailureKind.invalidContent, error.message);
		}

		final audioIndex = mapping.audioIndex;
		return NoteMappingResult.success(
			content,
			audioFileName: audioIndex == null ? null : extractSoundRef(note.fieldValues[audioIndex]),
		);
	}

	static final RegExp _blockContent = RegExp(r'<(script|style)\b[^>]*>.*?</\1\s*>', caseSensitive: false, dotAll: true);
	static final RegExp _soundTag = RegExp(r'\[sound:[^\]]*\]');
	static final RegExp _lineBreakTag = RegExp(r'<br\s*/?>|</(div|p|li|tr)\s*>', caseSensitive: false);
	static final RegExp _anyTag = RegExp(r'<[^>]*>');
	static final RegExp _entity = RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);');
	static final RegExp _spaces = RegExp(r'[ \t 　]+');
	static const Map<String, String> _namedEntities = {
		'amp': '&',
		'lt': '<',
		'gt': '>',
		'quot': '"',
		'apos': "'",
		'nbsp': ' ',
	};

	/// Converts an HTML field to plain text: drops script/style blocks, sound
	/// tags and markup, decodes entities and normalizes whitespace.
	/// [singleLine] joins lines with a space (for headwords and short fields).
	static String sanitizeHtml(String raw, {bool singleLine = false}) {
		var text = raw
			.replaceAll(_blockContent, '')
			.replaceAll(_soundTag, '')
			.replaceAll(_lineBreakTag, '\n')
			.replaceAll(_anyTag, '');
		text = text.replaceAllMapped(_entity, (match) => _decodeEntity(match.group(1)!) ?? match.group(0)!);

		final lines = text
			.split('\n')
			.map((line) => line.replaceAll(_spaces, ' ').trim())
			.where((line) => line.isNotEmpty);
		return lines.join(singleLine ? ' ' : '\n');
	}

	/// File name of the first `[sound:...]` tag, or null.
	static String? extractSoundRef(String raw) {
		final match = RegExp(r'\[sound:([^\]\r\n]+)\]').firstMatch(raw);
		final name = match?.group(1)?.trim();
		return name == null || name.isEmpty ? null : name;
	}

	static String? _decodeEntity(String body) {
		if (body.startsWith('#')) {
			final isHex = body.length > 1 && (body[1] == 'x' || body[1] == 'X');
			final codePoint = int.tryParse(body.substring(isHex ? 2 : 1), radix: isHex ? 16 : 10);
			final isValid = codePoint != null &&
				codePoint > 0 &&
				codePoint <= 0x10FFFF &&
				!(codePoint >= 0xD800 && codePoint <= 0xDFFF);
			return isValid ? String.fromCharCode(codePoint) : null;
		}
		return _namedEntities[body.toLowerCase()];
	}
}
