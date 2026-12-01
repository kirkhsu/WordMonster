/// Failures raised by infrastructure adapters and surfaced to the
/// application layer (OOD 4.1). Messages are English and must not contain
/// secrets or user content.
sealed class InfrastructureException implements Exception {
	const InfrastructureException(this.message);

	final String message;

	@override
	String toString() => '$runtimeType: $message';
}

/// The file is not a readable Anki package (bad zip, missing collection,
/// unsafe entries, corrupted metadata).
final class InvalidPackageException extends InfrastructureException {
	const InvalidPackageException(super.message);
}

/// The package or one of its entries exceeds a safety limit (zip bomb guard).
final class PackageTooLargeException extends InfrastructureException {
	const PackageTooLargeException(super.message);
}

/// The package uses a format this version cannot read (e.g. `collection.anki21b`).
final class UnsupportedPackageVersionException extends InfrastructureException {
	const UnsupportedPackageVersionException(super.message);
}

/// The device ran out of storage space.
final class StorageFullException extends InfrastructureException {
	const StorageFullException(super.message);
}

/// A database operation failed for a reason other than a full disk
/// (corruption, wrong encryption key, constraint violation, ...).
final class PersistenceException extends InfrastructureException {
	const PersistenceException(super.message);
}

/// The file is not a readable WordMonster backup (bad zip, unsafe entries,
/// missing or invalid data).
final class InvalidBackupException extends InfrastructureException {
	const InvalidBackupException(super.message);
}

/// The backup was written by a newer app version.
final class UnsupportedBackupVersionException extends InfrastructureException {
	const UnsupportedBackupVersionException(super.message);
}
