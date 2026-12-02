import '../../application/ports/anki_package_reader.dart';
import '../../application/ports/backup_store.dart';
import '../../application/ports/infrastructure_exception.dart';
import '../../application/ports/media_store.dart';
import '../../application/ports/reminder_scheduler.dart';
import '../../domain/domain.dart';

/// Web / LG webOS no-op media store (built-in decks and typed cards rely on TTS).
final class WebMediaStore implements MediaStore {
	const WebMediaStore();

	@override
	Future<AudioRef> saveAudio({
		required DeckId deckId,
		required CardId cardId,
		required String sourcePath,
		required String originalFileName,
	}) {
		throw UnsupportedError('Audio file import is not supported on Web / webOS');
	}

	@override
	Future<void> deleteAudio(List<AudioRef> refs) async {}

	@override
	Future<void> deleteByDeck(DeckId deckId) async {}

	@override
	String resolvePath(AudioRef ref) => ref.path;
}

/// Web / LG webOS fallback reader when local `.apkg` filesystem access is unavailable.
final class WebAnkiPackageReader implements AnkiPackageReader {
	const WebAnkiPackageReader();

	@override
	Future<AnkiPackage> read(String filePath) {
		throw const InvalidPackageException('Anki .apkg import requires native filesystem access');
	}
}

/// Web / LG webOS fallback backup store.
final class WebBackupStore implements BackupStore {
	const WebBackupStore();

	@override
	Future<BackupSummary> exportTo(String path) {
		throw const InvalidBackupException('File backup export is not supported on Web / webOS');
	}

	@override
	Future<BackupSummary> restoreFrom(String path) {
		throw const InvalidBackupException('File backup restore is not supported on Web / webOS');
	}
}

/// Web / LG webOS reminder scheduler: scheduled background notifications are
/// unsupported, matching Linux desktop behavior in Settings.
final class WebUnsupportedReminderScheduler implements ReminderScheduler {
	const WebUnsupportedReminderScheduler();

	@override
	bool get isSupported => false;

	@override
	Future<bool> requestPermission() async => false;

	@override
	Future<void> scheduleDaily(ReminderTime time, {required String title, required String body}) async {}

	@override
	Future<void> cancel() async {}
}
