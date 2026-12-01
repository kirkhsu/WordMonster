import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/media/file_media_store.dart';

void main() {
	late Directory workDir;
	late FileMediaStore store;
	late File source;

	setUp(() async {
		workDir = await Directory.systemTemp.createTemp('word_monster_media_');
		store = FileMediaStore('${workDir.path}/app', maxAudioBytes: 100);
		source = File('${workDir.path}/source.bin')..writeAsBytesSync(List<int>.filled(10, 9));
	});

	tearDown(() => workDir.delete(recursive: true));

	test('stores audio under a name derived from ids, not from the package', () async {
		// Arrange & Act
		final ref = await store.saveAudio(
			deckId: const DeckId('deck'),
			cardId: const CardId('card'),
			sourcePath: source.path,
			originalFileName: '../../evil name.MP3',
		);

		// Assert
		expect(ref.path, 'media/deck/card.mp3');
		expect(File(store.resolvePath(ref)).readAsBytesSync(), List<int>.filled(10, 9));
	});

	test('rejects unsupported formats, oversized files and unsafe ids', () async {
		// Arrange
		final big = File('${workDir.path}/big.mp3')..writeAsBytesSync(List<int>.filled(101, 0));

		// Act & Assert
		await expectLater(
			store.saveAudio(deckId: const DeckId('d'), cardId: const CardId('c'), sourcePath: source.path, originalFileName: 'a.jpg'),
			throwsArgumentError,
		);
		await expectLater(
			store.saveAudio(deckId: const DeckId('d'), cardId: const CardId('c'), sourcePath: big.path, originalFileName: 'a.mp3'),
			throwsArgumentError,
		);
		await expectLater(
			store.saveAudio(deckId: const DeckId('../d'), cardId: const CardId('c'), sourcePath: source.path, originalFileName: 'a.mp3'),
			throwsArgumentError,
		);
	});

	test('resolvePath refuses references outside the media folder', () {
		// Arrange & Act & Assert
		expect(() => store.resolvePath(const AudioRef('../secret.db')), throwsArgumentError);
	});

	test('deleteAudio and deleteByDeck remove files and tolerate missing ones', () async {
		// Arrange
		final a = await store.saveAudio(deckId: const DeckId('d'), cardId: const CardId('a'), sourcePath: source.path, originalFileName: 'a.mp3');
		final b = await store.saveAudio(deckId: const DeckId('d'), cardId: const CardId('b'), sourcePath: source.path, originalFileName: 'b.ogg');

		// Act
		await store.deleteAudio([a, const AudioRef('media/d/missing.mp3')]);

		// Assert
		expect(File(store.resolvePath(a)).existsSync(), isFalse);
		expect(File(store.resolvePath(b)).existsSync(), isTrue);

		// Act
		await store.deleteByDeck(const DeckId('d'));
		await store.deleteByDeck(const DeckId('never-existed'));

		// Assert
		expect(File(store.resolvePath(b)).existsSync(), isFalse);
	});
}
