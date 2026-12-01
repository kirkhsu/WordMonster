import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/ports/pronunciation_player.dart';
import '../../domain/domain.dart' show WordContent;
import '../../l10n/generated/app_localizations.dart';
import 'error_reporter.dart';

/// Speaker button that pronounces a word (FR-12). Tells the learner when
/// the device can neither play a recording nor synthesize speech.
class PronounceButton extends StatelessWidget {
	const PronounceButton({super.key, required this.content});

	final WordContent content;

	Future<void> _pronounce(BuildContext context) async {
		final messenger = ScaffoldMessenger.of(context);
		final unavailable = AppLocalizations.of(context).pronounceUnavailable;
		try {
			final result = await locator<PronunciationPlayer>().pronounce(content);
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
		return IconButton(
			key: const Key('pronounce'),
			tooltip: AppLocalizations.of(context).pronounce,
			icon: const Icon(Icons.volume_up),
			onPressed: () => _pronounce(context),
		);
	}
}
