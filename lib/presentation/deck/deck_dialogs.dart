import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../theme/app_theme.dart';

/// Asks for a deck name. Returns null when cancelled.
Future<String?> showCreateDeckDialog(BuildContext context) {
	return showDialog<String>(context: context, builder: (_) => const _CreateDeckDialog());
}

/// Owns its controller: disposing it when the dialog future completes would
/// be too early, because the exit animation still rebuilds the text field.
class _CreateDeckDialog extends StatefulWidget {
	const _CreateDeckDialog();

	@override
	State<_CreateDeckDialog> createState() => _CreateDeckDialogState();
}

class _CreateDeckDialogState extends State<_CreateDeckDialog> {
	final _controller = TextEditingController();

	@override
	void dispose() {
		_controller.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		return AlertDialog(
			icon: Icon(Icons.create_new_folder_outlined, color: Theme.of(context).colorScheme.primary, size: 28),
			title: Text(l10n.deckCreate),
			content: TextField(
				key: const Key('deck.nameField'),
				controller: _controller,
				autofocus: true,
				maxLength: Deck.maxNameLength,
				decoration: InputDecoration(labelText: l10n.deckNameLabel),
			),
			actions: [
				TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.actionCancel)),
				FilledButton(
					key: const Key('deck.saveName'),
					onPressed: () => Navigator.of(context).pop(_controller.text),
					child: Text(l10n.actionSave),
				),
			],
		);
	}
}

/// Confirms deck deletion (Q-F). Returns true only on explicit confirmation.
Future<bool> confirmDeleteDeck(BuildContext context, String deckName) async {
	final l10n = AppLocalizations.of(context);
	final confirmed = await showDialog<bool>(
		context: context,
		builder: (context) => AlertDialog(
			icon: Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error, size: 30),
			title: Text(l10n.deckDeleteConfirmTitle(deckName)),
			content: Text(l10n.deckDeleteConfirmBody),
			actions: [
				TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.actionCancel)),
				FilledButton(
					key: const Key('deck.confirmDelete'),
					style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
					onPressed: () => Navigator.of(context).pop(true),
					child: Text(l10n.actionDelete),
				),
			],
		),
	);
	return confirmed ?? false;
}

/// Collects a new word, or edits [initial]. Returns null when cancelled;
/// validation errors are shown inline and keep the dialog open. An edited
/// word keeps its audio recording.
Future<WordContent?> showAddCardDialog(BuildContext context, {WordContent? initial}) {
	return showDialog<WordContent>(context: context, builder: (_) => _AddCardDialog(initial: initial));
}

class _AddCardDialog extends StatefulWidget {
	const _AddCardDialog({this.initial});

	final WordContent? initial;

	@override
	State<_AddCardDialog> createState() => _AddCardDialogState();
}

class _AddCardDialogState extends State<_AddCardDialog> {
	late final _headword = TextEditingController(text: widget.initial?.headword);
	late final _meaning = TextEditingController(text: widget.initial?.meaningZh);
	late final _partOfSpeech = TextEditingController(text: widget.initial?.partOfSpeech);
	late final _phonetic = TextEditingController(text: widget.initial?.phonetic);
	late final _example = TextEditingController(text: widget.initial?.exampleSentence);
	String? _error;

	@override
	void dispose() {
		for (final controller in [_headword, _meaning, _partOfSpeech, _phonetic, _example]) {
			controller.dispose();
		}
		super.dispose();
	}

	void _save() {
		try {
			Navigator.of(context).pop(WordContent(
				headword: _headword.text,
				meaningZh: _meaning.text,
				partOfSpeech: _partOfSpeech.text,
				phonetic: _phonetic.text,
				exampleSentence: _example.text,
				audioRef: widget.initial?.audioRef,
			));
		} on InvalidWordContentException catch (error) {
			setState(() => _error = ErrorMessages.of(AppLocalizations.of(context), error));
		}
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final colors = AppColors.of(context);
		Widget field(Key key, TextEditingController controller, String label, {int maxLines = 1}) => Padding(
			padding: const EdgeInsets.only(bottom: 12),
			child: TextField(
				key: key,
				controller: controller,
				maxLines: maxLines,
				decoration: InputDecoration(labelText: label),
			),
		);
		return AlertDialog(
			title: Text(widget.initial == null ? l10n.deckAddCard : l10n.cardEdit),
			content: SizedBox(
				width: 400,
				child: SingleChildScrollView(
					child: Column(
						mainAxisSize: MainAxisSize.min,
						crossAxisAlignment: CrossAxisAlignment.stretch,
						children: [
							field(const Key('card.headword'), _headword, l10n.cardHeadword),
							field(const Key('card.meaning'), _meaning, l10n.cardMeaning, maxLines: 3),
							field(const Key('card.partOfSpeech'), _partOfSpeech, l10n.cardPartOfSpeech),
							field(const Key('card.phonetic'), _phonetic, l10n.cardPhonetic),
							field(const Key('card.example'), _example, l10n.cardExample, maxLines: 3),
							if (_error != null)
								Container(
									padding: const EdgeInsets.all(12),
									decoration: BoxDecoration(
										color: colors.dangerContainer,
										borderRadius: BorderRadius.circular(12),
									),
									child: Row(
										children: [
											Icon(Icons.error_outline_rounded, size: 18, color: colors.onDangerContainer),
											const SizedBox(width: 8),
											Expanded(
												child: Text(_error!, style: TextStyle(color: colors.onDangerContainer, fontSize: 13)),
											),
										],
									),
								),
						],
					),
				),
			),
			actions: [
				TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.actionCancel)),
				FilledButton(key: const Key('card.save'), onPressed: _save, child: Text(l10n.actionSave)),
			],
		);
	}
}
