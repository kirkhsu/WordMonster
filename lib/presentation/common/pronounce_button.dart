import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/ports/pronunciation_player.dart';
import '../../application/pronunciation/speakable_text.dart';
import '../../domain/domain.dart' show WordContent;
import '../../l10n/generated/app_localizations.dart';
import 'error_reporter.dart';

/// Speaker button that pronounces a word or reads its example sentence
/// (FR-12). Tells the learner when nothing can be played on this device.
class PronounceButton extends StatelessWidget {
	/// Pronounces the headword.
	const PronounceButton({super.key, required this.content}) : example = false;

	/// Reads the example sentence. Build it only when [hasSpeakableExample].
	const PronounceButton.example({super.key, required this.content}) : example = true;

	final WordContent content;
	final bool example;

	/// Whether the example sentence has English text to read.
	static bool hasSpeakableExample(WordContent content) => SpeakableText.example(content.exampleSentence) != null;

	Future<void> _play(BuildContext context) async {
		final messenger = ScaffoldMessenger.of(context);
		final l10n = AppLocalizations.of(context);
		final unavailable = example ? l10n.pronounceExampleUnavailable : l10n.pronounceUnavailable;
		final player = locator<PronunciationPlayer>();
		try {
			final result = example ? await player.speakExample(content) : await player.pronounce(content);
			if (result == PronunciationResult.unavailable) {
				messenger.showSnackBar(SnackBar(content: Text(unavailable)));
			}
		} catch (error, stackTrace) {
			reportError('PronounceButton', error, stackTrace);
			messenger.showSnackBar(SnackBar(content: Text(unavailable)));
		}
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final scheme = Theme.of(context).colorScheme;
		return IconButton.filledTonal(
			key: Key(example ? 'pronounce.example' : 'pronounce'),
			tooltip: example ? l10n.pronounceExample : l10n.pronounce,
			style: IconButton.styleFrom(
				backgroundColor: scheme.primaryContainer.withValues(alpha: 0.7),
				foregroundColor: scheme.onPrimaryContainer,
			),
			icon: Icon(example ? Icons.record_voice_over_rounded : Icons.volume_up_rounded, size: 20),
			onPressed: () => _play(context),
		);
	}
}
