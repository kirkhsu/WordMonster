import '../../application/ports/infrastructure_exception.dart';
import '../../domain/domain.dart';
import '../../l10n/generated/app_localizations.dart';

/// Maps errors to user-facing text. Exception messages are English and meant
/// for logs, so they are never shown to the learner.
abstract final class ErrorMessages {
	static String of(AppLocalizations l10n, Object error) => switch (error) {
		InvalidPackageException() => l10n.errorInvalidPackage,
		UnsupportedPackageVersionException() => l10n.errorUnsupportedPackage,
		PackageTooLargeException() => l10n.errorPackageTooLarge,
		StorageFullException() => l10n.errorStorageFull,
		InvalidBackupException() => l10n.errorInvalidBackup,
		UnsupportedBackupVersionException() => l10n.errorUnsupportedBackup,
		DeckNotEditableException() => l10n.errorDeckNotEditable,
		InsufficientLearnedCardsException() => l10n.errorNotEnoughCards,
		InvalidWordContentException() => l10n.errorInvalidWord,
		InvalidDeckNameException() => l10n.errorInvalidDeckName,
		InvalidStudySettingsException() => l10n.errorInvalidSettings,
		_ => l10n.errorUnexpected,
	};
}
