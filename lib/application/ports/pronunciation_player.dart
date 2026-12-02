import '../../domain/domain.dart';

/// What [PronunciationPlayer.pronounce] ended up doing.
enum PronunciationResult {
	/// Played the card's imported recording.
	playedAudio,

	/// No usable recording; read the text with text-to-speech.
	spokeText,

	/// Nothing could be played: no recording and no text-to-speech engine,
	/// or (for examples) no English text to read.
	unavailable,
}

/// Pronounces a word and reads its example sentence (FR-12).
abstract interface class PronunciationPlayer {
	/// The imported recording first, text-to-speech of the headword as the
	/// fallback.
	Future<PronunciationResult> pronounce(WordContent content);

	/// Reads the English part of the example sentence with text-to-speech
	/// (see SpeakableText.example); imported recordings are of the headword
	/// only, so there is no recording to prefer.
	Future<PronunciationResult> speakExample(WordContent content);
}
