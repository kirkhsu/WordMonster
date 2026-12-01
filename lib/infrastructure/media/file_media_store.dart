import 'dart:io';

import 'package:path/path.dart' as p;

import '../../application/ports/infrastructure_exception.dart';
import '../../application/ports/media_store.dart';
import '../../domain/domain.dart';

/// Stores audio under `<root>/media/<deckId>/<cardId>.<ext>`.
///
/// File names are derived from ids, never from package content, so a hostile
/// `.apkg` cannot choose where files are written.
///
/// Uses synchronous I/O for these small files on purpose: on desktop
/// embedders every async file operation round-trips through the platform main
/// loop (measured ~35x slower than sync for 1,000 copies on Linux). Callers
/// processing many files should yield periodically to keep the UI responsive.
final class FileMediaStore implements MediaStore {
	FileMediaStore(this._rootPath, {this.maxAudioBytes = defaultMaxAudioBytes});

	static const int defaultMaxAudioBytes = 32 * 1024 * 1024;
	static const String mediaFolder = 'media';

	/// errno for "No space left on device" on Linux, Android and iOS/macOS.
	static const Set<int> _noSpaceErrorCodes = {28};

	static final RegExp _safeId = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

	final String _rootPath;
	final int maxAudioBytes;
	final Set<String> _createdDirectories = <String>{};

	@override
	Future<AudioRef> saveAudio({
		required DeckId deckId,
		required CardId cardId,
		required String sourcePath,
		required String originalFileName,
	}) async {
		final extension = AudioFormats.extensionOf(originalFileName);
		if (extension == null) {
			throw ArgumentError.value(originalFileName, 'originalFileName', 'unsupported audio format');
		}
		_checkId(deckId.value);
		_checkId(cardId.value);

		final source = File(sourcePath);
		final relative = '$mediaFolder/${deckId.value}/${cardId.value}.$extension';
		final target = File(p.join(_rootPath, relative));
		try {
			if (source.lengthSync() > maxAudioBytes) {
				throw ArgumentError('audio file exceeds $maxAudioBytes bytes');
			}
			// Remember only after a successful create, so a failed attempt is retried.
			if (!_createdDirectories.contains(target.parent.path)) {
				target.parent.createSync(recursive: true);
				_createdDirectories.add(target.parent.path);
			}
			source.copySync(target.path);
		} on FileSystemException catch (error) {
			if (_noSpaceErrorCodes.contains(error.osError?.errorCode)) {
				throw const StorageFullException('No space left while saving audio');
			}
			rethrow;
		}
		return AudioRef(relative);
	}

	/// Forgets created folders, e.g. after a backup restore replaced them.
	void invalidateDirectoryCache() => _createdDirectories.clear();

	@override
	Future<void> deleteAudio(List<AudioRef> refs) async {
		for (final ref in refs) {
			try {
				final file = File(resolvePath(ref));
				if (await file.exists()) {
					await file.delete();
				}
			} on Object {
				// Best effort: a leftover file is harmless; keep cleaning the rest.
			}
		}
	}

	@override
	Future<void> deleteByDeck(DeckId deckId) async {
		_checkId(deckId.value);
		final directory = Directory(p.join(_rootPath, mediaFolder, deckId.value));
		_createdDirectories.remove(directory.path);
		if (await directory.exists()) {
			await directory.delete(recursive: true);
		}
	}

	@override
	String resolvePath(AudioRef ref) {
		final mediaRoot = p.normalize(p.join(_rootPath, mediaFolder));
		final resolved = p.normalize(p.join(_rootPath, ref.path));
		if (!p.isWithin(mediaRoot, resolved)) {
			throw ArgumentError.value(ref.path, 'ref', 'points outside the media folder');
		}
		return resolved;
	}

	static void _checkId(String id) {
		if (!_safeId.hasMatch(id)) {
			throw ArgumentError.value(id, 'id', 'is not safe to use in a file name');
		}
	}
}
