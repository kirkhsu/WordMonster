import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../../application/ports/pronunciation_player.dart';
import '../../application/pronunciation/speakable_text.dart';
import '../../domain/domain.dart';

/// Pronunciation player for Web browsers and LG webOS TV Chromium using the
/// standard Web Speech API (`window.speechSynthesis`).
final class WebPronunciationPlayer implements PronunciationPlayer {
	const WebPronunciationPlayer();

	bool get _speechSupported {
		try {
			return web.window.has('speechSynthesis');
		} on Object {
			return false;
		}
	}

	@override
	Future<PronunciationResult> pronounce(WordContent content) => _speak(content.headword);

	@override
	Future<PronunciationResult> speakExample(WordContent content) async {
		final text = SpeakableText.example(content.exampleSentence);
		if (text == null) {
			return PronunciationResult.unavailable;
		}
		return _speak(text);
	}

	Future<PronunciationResult> _speak(String text) async {
		if (!_speechSupported) {
			return PronunciationResult.unavailable;
		}
		final trimmed = text.trim();
		if (trimmed.isEmpty) {
			return PronunciationResult.unavailable;
		}
		final synth = web.window.speechSynthesis;
		synth.cancel();
		final utterance = web.SpeechSynthesisUtterance(trimmed)..lang = 'en-US';
		synth.speak(utterance);
		return PronunciationResult.spokeText;
	}
}
