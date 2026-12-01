import '../../domain/domain.dart';

/// Audio formats the app accepts from imports (Q-E: audio only, no images).
abstract final class AudioFormats {
	static const Set<String> supportedExtensions = {'mp3', 'ogg', 'oga', 'wav', 'm4a', 'aac', 'opus', 'flac'};

	/// Lower-case extension of [fileName] if it is a supported audio format.
	static String? extensionOf(String fileName) {
		final dot = fileName.lastIndexOf('.');
		if (dot < 0 || dot == fileName.length - 1) {
			return null;
		}
		final extension = fileName.substring(dot + 1).toLowerCase();
		return supportedExtensions.contains(extension) ? extension : null;
	}
}

/// Stores card audio in app storage.
abstract interface class MediaStore {
	/// Copies the audio at [sourcePath] for [cardId]. The stored name is derived
	/// from [cardId], never from [originalFileName] (which comes from an
	/// untrusted package and is only used for its extension).
	///
	/// Throws [ArgumentError] for unsupported formats or oversized files and
	/// StorageFullException when the device is out of space.
	Future<AudioRef> saveAudio({
		required DeckId deckId,
		required CardId cardId,
		required String sourcePath,
		required String originalFileName,
	});

	/// Best-effort removal, used to clean up after a rolled-back import.
	Future<void> deleteAudio(List<AudioRef> refs);

	/// Removes all audio of a deck (Q-F).
	Future<void> deleteByDeck(DeckId deckId);

	/// Absolute path for playback.
	String resolvePath(AudioRef ref);
}
