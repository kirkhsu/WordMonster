import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_monster/application/deck/built_in_deck_provisioner.dart';
import 'package:word_monster/application/ports/word_bank_source.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';
import 'package:word_monster/infrastructure/persistence/drift_card_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_deck_repository.dart';
import 'package:word_monster/infrastructure/persistence/drift_unit_of_work.dart';
import 'package:word_monster/infrastructure/word_bank/asset_word_bank_source.dart';

import '../helpers/test_doubles.dart';

final class FakeWordBank implements WordBankSource {
	List<WordBankDeck> decks = <WordBankDeck>[];

	@override
	Future<List<WordBankDeck>> loadDecks() async => decks;
}

WordBankDeck deck(String version, List<(String, String)> words) => WordBankDeck(
	key: 'junior',
	name: '國中基礎',
	version: version,
	entries: [for (final (word, meaning) in words) WordBankEntry(headword: word, meaningZh: meaning)],
);

void main() {
	late AppDatabase db;
	late DriftCardRepository cards;
	late DriftDeckRepository decks;
	late FakeWordBank bank;
	late BuiltInDeckProvisioner provisioner;
	const deckId = DeckId('builtin-junior');

	setUp(() {
		db = newTestDatabase(seedDecks: false);
		cards = DriftCardRepository(db);
		decks = DriftDeckRepository(db);
		bank = FakeWordBank();
		provisioner = BuiltInDeckProvisioner(source: bank, decks: decks, cards: cards, unitOfWork: DriftUnitOfWork(db), ids: SequentialIdGenerator());
	});
	tearDown(() => db.close());

	test('installs a built-in, read-only deck with its words', () async {
		// Arrange
		bank.decks = [deck('1', [('apple', '蘋果'), ('book', '書')])];

		// Act
		final report = await provisioner.ensureProvisioned();

		// Assert
		expect(report.decksCreated, 1);
		expect(report.cardsAdded, 2);
		final installed = (await decks.findById(deckId))!;
		expect(installed.source, DeckSource.builtIn);
		expect(installed.builtInVersion, '1');
		expect(installed.isContentEditable, isFalse);
		expect((await cards.findNew(deckId, 10)).map((c) => c.content.headword), ['apple', 'book']);
	});

	test('does nothing when the version is unchanged', () async {
		// Arrange
		bank.decks = [deck('1', [('apple', '蘋果')])];
		await provisioner.ensureProvisioned();

		// Act
		final report = await provisioner.ensureProvisioned();

		// Assert
		expect(report.decksCreated + report.decksUpdated + report.cardsAdded + report.cardsUpdated, 0);
	});

	test('an upgrade updates changed words, adds new ones and keeps progress and removed words', () async {
		// Arrange: install v1, then study "apple"
		bank.decks = [deck('1', [('apple', '蘋果'), ('book', '書')])];
		await provisioner.ensureProvisioned();
		final apple = (await cards.findNew(deckId, 10)).first;
		final dueAt = DateTime(2026, 12, 20);
		await cards.save(Card.restore(
			id: apple.id,
			deckId: deckId,
			content: apple.content,
			state: CardState.review,
			memory: MemoryState(stability: 10, difficulty: 5, lastReviewedAt: DateTime(2026, 12, 10)),
			dueAt: dueAt,
			learningStep: null,
			scheduledDays: 10,
			reps: 3,
			lapses: 0,
		));
		bank.decks = [deck('2', [('Apple', '蘋果（水果）'), ('cat', '貓')])];

		// Act
		final report = await provisioner.ensureProvisioned();

		// Assert
		expect(report.decksUpdated, 1);
		expect(report.cardsUpdated, 1);
		expect(report.cardsAdded, 1);
		final upgraded = (await cards.findById(apple.id))!;
		expect(upgraded.content.meaningZh, '蘋果（水果）');
		expect(upgraded.dueAt, dueAt);
		expect(upgraded.reps, 3);
		final all = await cards.findByDeck(deckId, offset: 0, limit: 10);
		expect(all.map((c) => c.content.headwordKey).toSet(), {'apple', 'book', 'cat'});
		expect((await decks.findById(deckId))!.builtInVersion, '2');
	});

	test('skips invalid entries instead of failing the whole deck', () async {
		// Arrange
		bank.decks = [deck('1', [('apple', '蘋果'), ('', '空白'), ('book', '')])];

		// Act
		final report = await provisioner.ensureProvisioned();

		// Assert
		expect(report.cardsAdded, 1);
		expect(report.entriesSkipped, 2);
	});

	group('AssetWordBankSource', () {
		test('the bundled index is valid (currently empty, decision c)', () async {
			// Arrange
			final source = AssetWordBankSource(loadString: (path) => File(path).readAsString());

			// Act & Assert
			expect(await source.loadDecks(), isEmpty);
		});

		test('parses a deck file and requires a recorded licence and source', () {
			// Arrange
			const valid = '{"key": "junior", "name": "國中", "version": "1", "license": "CC0", "source": "self-authored",'
				' "words": [{"headword": "apple", "meaningZh": "蘋果", "partOfSpeech": "n."}]}';
			const noLicense = '{"key": "junior", "name": "國中", "version": "1", "source": "x", "words": []}';

			// Act
			final parsed = AssetWordBankSource.parseDeck(valid);

			// Assert
			expect(parsed.entries.single.partOfSpeech, 'n.');
			expect(() => AssetWordBankSource.parseDeck(noLicense), throwsFormatException);
		});

		test('rejects deck paths outside the word bank folder', () async {
			// Arrange
			final source = AssetWordBankSource(loadString: (path) async => '{"decks": ["assets/word_bank/../monsters/species.json"]}');

			// Act & Assert
			await expectLater(source.loadDecks(), throwsFormatException);
		});
	});
}
