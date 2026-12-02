import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:logging/logging.dart';

import '../../application/ports/media_store.dart';
import '../../application/ports/pronunciation_player.dart';
import '../../application/pronunciation/speakable_text.dart';
import '../../domain/domain.dart';

/// Plays a local audio file.
abstract interface class AudioBackend {
	Future<void> playFile(String path);
}

/// Reads text aloud with the platform text-to-speech engine.
abstract interface class SpeechBackend {
	bool get isAvailable;
	Future<void> speak(String text);
}

/// FR-12: the imported recording first, text-to-speech as the fallback
/// (e.g. for cards the learner typed in, which have no recording).
final class AudioFirstPronunciationPlayer implements PronunciationPlayer {
	AudioFirstPronunciationPlayer({required MediaStore media, required AudioBackend audio, required SpeechBackend speech})
		: _media = media,
			_audio = audio,
			_speech = speech;

	static final Logger _log = Logger('PronunciationPlayer');

	final MediaStore _media;
	final AudioBackend _audio;
	final SpeechBackend _speech;

	@override
	Future<PronunciationResult> pronounce(WordContent content) async {
		final ref = content.audioRef;
		if (ref != null) {
			try {
				final path = _media.resolvePath(ref);
				if (File(path).existsSync()) {
					await _audio.playFile(path);
					return PronunciationResult.playedAudio;
				}
				_log.warning('Audio file missing, falling back to speech');
			} on Object catch (error) {
				// A broken file or audio backend must not block the fallback.
				_log.warning('Audio playback failed, falling back to speech: ${error.runtimeType}');
			}
		}
		if (_speech.isAvailable) {
			await _speech.speak(content.headword);
			return PronunciationResult.spokeText;
		}
		return PronunciationResult.unavailable;
	}

	@override
	Future<PronunciationResult> speakExample(WordContent content) async {
		final text = SpeakableText.example(content.exampleSentence);
		if (text == null || !_speech.isAvailable) {
			return PronunciationResult.unavailable;
		}
		await _speech.speak(text);
		return PronunciationResult.spokeText;
	}
}

/// `audioplayers` backend (Android, iOS, macOS, Windows, Linux).
final class AudioplayersBackend implements AudioBackend {
	final AudioPlayer _player = AudioPlayer();

	@override
	Future<void> playFile(String path) async {
		await _player.stop();
		await _player.play(DeviceFileSource(path));
	}
}

/// `flutter_tts` backend. The plugin has no Linux implementation.
final class FlutterTtsBackend implements SpeechBackend {
	final FlutterTts _tts = FlutterTts();
	bool _configured = false;

	@override
	bool get isAvailable => Platform.isAndroid || Platform.isIOS || Platform.isMacOS || Platform.isWindows;

	@override
	Future<void> speak(String text) async {
		if (!_configured) {
			await _tts.setLanguage('en-US');
			_configured = true;
		}
		await _tts.stop();
		await _tts.speak(text);
	}
}
