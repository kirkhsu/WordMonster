import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../application/backup/backup_service.dart';
import '../../application/learner/learner_service.dart';
import '../../domain/domain.dart' show Clock;
import '../../l10n/generated/app_localizations.dart';
import '../common/error_messages.dart';
import '../common/error_reporter.dart';
import 'backup_file_gateway.dart';

/// Export / restore controls for the settings screen (FR-14).
class BackupSection extends StatefulWidget {
	const BackupSection({super.key, this.onRestored});

	/// Called after a successful restore so the caller can reload.
	final VoidCallback? onRestored;

	@override
	State<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<BackupSection> {
	bool _busy = false;

	Future<void> _run(Future<String?> Function(AppLocalizations l10n) action) async {
		final l10n = AppLocalizations.of(context);
		final messenger = ScaffoldMessenger.of(context);
		setState(() => _busy = true);
		try {
			final message = await action(l10n);
			if (message != null) {
				messenger.showSnackBar(SnackBar(content: Text(message)));
			}
		} catch (error, stackTrace) {
			reportError('BackupSection', error, stackTrace);
			messenger.showSnackBar(SnackBar(content: Text(ErrorMessages.of(l10n, error))));
		} finally {
			if (mounted) {
				setState(() => _busy = false);
			}
		}
	}

	Future<String?> _export(AppLocalizations l10n) async {
		final files = locator<BackupFileGateway>();
		final path = await files.chooseExportPath(BackupService.suggestedFileName(locator<Clock>().now()));
		if (path == null) {
			return null;
		}
		final summary = await locator<BackupService>().export(path);
		await files.deliver(path);
		return l10n.backupExported(summary.decks, summary.cards);
	}

	/// Asks before showing any progress: the warning must come first, and a
	/// spinner behind an unanswered dialog would suggest work already started.
	Future<void> _confirmAndRestore() async {
		final l10n = AppLocalizations.of(context);
		final confirmed = await showDialog<bool>(
			context: context,
			builder: (context) => AlertDialog(
				title: Text(l10n.backupRestoreConfirmTitle),
				content: Text(l10n.backupRestoreConfirmBody),
				actions: [
					TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.actionCancel)),
					FilledButton(
						key: const Key('backup.confirmRestore'),
						style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
						onPressed: () => Navigator.of(context).pop(true),
						child: Text(l10n.backupRestoreConfirm),
					),
				],
			),
		);
		if ((confirmed ?? false) && mounted) {
			await _run(_restore);
		}
	}

	Future<String?> _restore(AppLocalizations l10n) async {
		final path = await locator<BackupFileGateway>().pickBackupFile();
		if (path == null) {
			return null;
		}
		final (summary, _) = await locator<BackupService>().restore(
			path,
			reminderText: ReminderText(title: l10n.reminderTitle, body: l10n.reminderBody),
		);
		widget.onRestored?.call();
		return l10n.backupRestored(summary.decks, summary.cards);
	}

	@override
	Widget build(BuildContext context) {
		final l10n = AppLocalizations.of(context);
		final theme = Theme.of(context);
		return Column(
			crossAxisAlignment: CrossAxisAlignment.stretch,
			children: [
				Text(l10n.backupSection, style: theme.textTheme.titleMedium),
				const SizedBox(height: 4),
				Text(l10n.backupWarning, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
				const SizedBox(height: 12),
				if (_busy)
					Row(children: [const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)), const SizedBox(width: 12), Text(l10n.backupWorking)])
				else ...[
					OutlinedButton.icon(
						key: const Key('backup.export'),
						icon: const Icon(Icons.upload_file),
						label: Text(l10n.backupExport),
						onPressed: () => _run(_export),
					),
					const SizedBox(height: 8),
					OutlinedButton.icon(
						key: const Key('backup.restore'),
						icon: const Icon(Icons.settings_backup_restore),
						label: Text(l10n.backupRestore),
						onPressed: _confirmAndRestore,
					),
				],
			],
		);
	}
}
