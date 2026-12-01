/// Counts of what a backup contains.
final class BackupSummary {
	const BackupSummary({
		required this.createdAt,
		required this.decks,
		required this.cards,
		required this.reviewLogs,
		required this.mediaFiles,
	});

	final DateTime createdAt;
	final int decks;
	final int cards;
	final int reviewLogs;
	final int mediaFiles;
}

/// Full export / restore of the learner's data (FR-14).
abstract interface class BackupStore {
	/// Writes everything (decks, cards, history, progress, collection,
	/// settings, audio) to [path].
	Future<BackupSummary> exportTo(String path);

	/// Replaces all current data with the backup at [path], all or nothing.
	/// Throws InvalidBackupException, UnsupportedBackupVersionException,
	/// StorageFullException.
	Future<BackupSummary> restoreFrom(String path);
}
