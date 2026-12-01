import 'package:logging/logging.dart';

import '../../domain/domain.dart';
import '../ports/id_generator.dart';
import '../ports/word_bank_source.dart';

/// What [BuiltInDeckProvisioner.ensureProvisioned] changed.
final class ProvisionReport {
	const ProvisionReport({required this.decksCreated, required this.decksUpdated, required this.cardsAdded, required this.cardsUpdated, required this.entriesSkipped});

	final int decksCreated;
	final int decksUpdated;
	final int cardsAdded;
	final int cardsUpdated;

	/// Entries that failed WordContent validation (logged, never fatal).
	final int entriesSkipped;
}

/// Installs and upgrades the built-in decks (FR-15, BR-11).
///
/// Decks are identified by `builtin-<key>` and words by their headword key,
/// so learning progress survives upgrades: changed words get new content but
/// keep their schedule; new words are added; words removed from the bundled
/// list are kept so no progress is lost. Unchanged versions are skipped.
final class BuiltInDeckProvisioner {
	BuiltInDeckProvisioner({
		required WordBankSource source,
		required DeckRepository decks,
		required CardRepository cards,
		required UnitOfWork unitOfWork,
		required IdGenerator ids,
	})  : _source = source,
			_decks = decks,
			_cards = cards,
			_unitOfWork = unitOfWork,
			_ids = ids;

	static final Logger _log = Logger('BuiltInDeckProvisioner');
	static const int _batchSize = 500;

	final WordBankSource _source;
	final DeckRepository _decks;
	final CardRepository _cards;
	final UnitOfWork _unitOfWork;
	final IdGenerator _ids;

	static DeckId deckIdFor(String key) => DeckId('builtin-$key');

	Future<ProvisionReport> ensureProvisioned() async {
		var created = 0;
		var updated = 0;
		var added = 0;
		var changed = 0;
		var skipped = 0;
		for (final spec in await _source.loadDecks()) {
			await _unitOfWork.run(() async {
				final id = deckIdFor(spec.key);
				final existing = await _decks.findById(id);
				if (existing != null && existing.builtInVersion == spec.version) {
					return;
				}
				existing == null ? created++ : updated++;
				await _decks.save(Deck.restore(id: id, name: spec.name, source: DeckSource.builtIn, builtInVersion: spec.version));

				final index = await _cards.findHeadwordIndex(id);
				final pending = <Card>[];
				for (final entry in spec.entries) {
					final WordContent content;
					try {
						content = WordContent(
							headword: entry.headword,
							meaningZh: entry.meaningZh,
							partOfSpeech: entry.partOfSpeech,
							phonetic: entry.phonetic,
							exampleSentence: entry.exampleSentence,
						);
					} on InvalidWordContentException catch (error) {
						skipped++;
						_log.warning('Skipped invalid entry in built-in deck ${spec.key}: ${error.message}');
						continue;
					}
					final existingId = index[content.headwordKey];
					if (existingId == null) {
						final card = Card.createNew(id: CardId(_ids.newId()), deckId: id, content: content);
						index[content.headwordKey] = card.id;
						pending.add(card);
						added++;
					} else {
						final card = (await _cards.findById(existingId))!;
						if (card.content != content) {
							card.editContent(content);
							pending.add(card);
							changed++;
						}
					}
					if (pending.length >= _batchSize) {
						await _cards.saveAll(List.of(pending));
						pending.clear();
					}
				}
				if (pending.isNotEmpty) {
					await _cards.saveAll(pending);
				}
			});
		}
		return ProvisionReport(decksCreated: created, decksUpdated: updated, cardsAdded: added, cardsUpdated: changed, entriesSkipped: skipped);
	}
}
