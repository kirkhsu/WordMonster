/// Anti-corruption layer DTOs: the only shape in which Anki data enters the
/// application. Anki concepts (models, HTML, media numbering) stop here.
library;

/// One Anki note type ("model") found in a package.
final class AnkiNoteType {
	AnkiNoteType({
		required this.name,
		required List<String> fieldNames,
		required this.noteCount,
	}) : fieldNames = List<String>.unmodifiable(fieldNames);

	final String name;
	final List<String> fieldNames;
	final int noteCount;
}

/// One Anki note: raw field values (may contain HTML and `[sound:...]` tags).
final class AnkiNote {
	AnkiNote({
		required this.noteId,
		required this.noteTypeName,
		required this.fieldNames,
		required List<String> fieldValues,
	}) : fieldValues = List<String>.unmodifiable(fieldValues);

	final int noteId;
	final String noteTypeName;
	final List<String> fieldNames;
	final List<String> fieldValues;
}

/// An opened package. Holds temporary files: always call [dispose].
abstract interface class AnkiPackage {
	/// Name of the deck holding most cards in the package.
	String get deckName;

	/// Note types that have at least one note, most notes first.
	List<AnkiNoteType> get noteTypes;

	List<AnkiNote> get notes;

	/// Extracts the media file referenced in note fields as [fileName] to a
	/// temporary path. Returns null when it is missing, oversized or corrupt.
	Future<String?> extractMedia(String fileName);

	/// Closes the package and deletes its temporary files.
	Future<void> dispose();
}

abstract interface class AnkiPackageReader {
	/// Opens and validates an `.apkg` file.
	///
	/// Throws InvalidPackageException, PackageTooLargeException or
	/// UnsupportedPackageVersionException.
	Future<AnkiPackage> read(String filePath);
}
