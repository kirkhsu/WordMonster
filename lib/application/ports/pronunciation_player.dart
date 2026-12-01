import '../../domain/domain.dart';

/// What [PronunciationPlayer.pronounce] ended up doing.
enum PronunciationResult {
	/// Played the card's imported recording.
	playedAudio,

	/// No usable recording; read the headword with text-to-speech.
	spokeText,

	/// Neither a recording nor text-to-speech is available on this device.
	unavailable,
}

/// Pronounces a word (FR-12): the imported recording first, text-to-speech
/// as the fallback.
abstract interface class PronunciationPlayer {
	Future<PronunciationResult> pronounce(WordContent content);
}
