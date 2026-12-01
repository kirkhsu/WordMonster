import '../../domain/domain.dart';
import '../ports/anki_package_reader.dart';
import '../ports/id_generator.dart';
import '../ports/infrastructure_exception.dart';
import '../ports/media_store.dart';
import 'anki_note_mapper.dart';
import 'field_mapping.dart';

/// What to import and how (OOD 2.3).
final class ImportApkgCommand {
	/// [targetDeckId] and [newDeckName] are mutually exclusive; when both are
	/// null a new deck named after the package's deck is created.
	ImportApkgCommand({
		required this.filePath,
		required this.mapping,
		this.targetDeckId,
		this.newDeckName,
		this.duplicatePolicy = DuplicatePolicy.skip,
	}) {
		if (targetDeckId != null && newDeckName != null) {
			throw ArgumentError('targetDeckId and newDeckName are mutually exclusive');
		}
	}

	final String filePath;
	final FieldMapping mapping;
	final DeckId? targetDeckId;
	final String? newDeckName;
	final DuplicatePolicy duplicatePolicy;
}

/// Summary shown before importing, so the learner can adjust the mapping.
final class ImportPreview {
	ImportPreview({
		required this.deckName,
		required this.noteCount,
		required List<AnkiNoteType> noteTypes,
		required List<AnkiNote> samples,
		required this.suggestedMapping,
	})  : noteTypes = List<AnkiNoteType>.unmodifiable(noteTypes),
			samples = List<AnkiNote>.unmodifiable(samples);

	final String deckName;
	final int noteCount;

	/// Most notes first; the first one is the suggested type to import.
	final List<AnkiNoteType> noteTypes;

	/// A few notes of the first note type.
	final List<AnkiNote> samples;

	/// Null when the package has no note type with at least two fields.
	final FieldMapping? suggestedMapping;

	List<String> get fieldNames => noteTypes.isEmpty ? const [] : noteTypes.first.fieldNames;
}

/// Imports Anki `.apkg` packages (FR-02, BR-10, US-01).
final class ImportDeckService {
	ImportDeckService({
		required AnkiPackageReader reader,
		required DeckRepository decks,
		required CardRepository cards,
		required MediaStore media,
		required UnitOfWork unitOfWork,
		required DomainEventBus eventBus,
		required IdGenerator ids,
		required Clock clock,
		AnkiNoteMapper mapper = const AnkiNoteMapper(),
	})  : _reader = reader,
			_decks = decks,
			_cards = cards,
			_media = media,
			_unitOfWork = unitOfWork,
			_eventBus = eventBus,
			_ids = ids,
			_clock = clock,
			_mapper = mapper;

	static const int sampleCount = 3;

	/// Cards are written in batches to bound memory and statement size.
	static const int saveBatchSize = 500;

	static const String fallbackDeckName = 'Imported deck';

	/// Notes processed between yields to the event loop, so the UI keeps
	/// animating while media is copied with synchronous I/O.
	static const int yieldInterval = 100;

	final AnkiPackageReader _reader;
	final DeckRepository _decks;
	final CardRepository _cards;
	final MediaStore _media;
	final UnitOfWork _unitOfWork;
	final DomainEventBus _eventBus;
	final IdGenerator _ids;
	final Clock _clock;
	final AnkiNoteMapper _mapper;

	/// Reads the package without writing anything.
	Future<ImportPreview> previewApkg(String filePath) async {
		final package = await _reader.read(filePath);
		try {
			final primary = package.noteTypes.isEmpty ? null : package.noteTypes.first;
			return ImportPreview(
				deckName: package.deckName,
				noteCount: package.notes.length,
				noteTypes: package.noteTypes,
				samples: primary == null
					? const []
					: package.notes.where((note) => note.noteTypeName == primary.name).take(sampleCount).toList(),
				suggestedMapping: primary == null ? null : FieldMapping.suggestFrom(primary.name, primary.fieldNames),
			);
		} finally {
			await package.dispose();
		}
	}

	/// Imports every note of the mapping's note type in one transaction.
	/// Per-note problems are recorded in the report; a fatal error rolls back
	/// everything, including copied audio files (NFR-09).
	Future<ImportReport> importApkg(ImportApkgCommand command) async {
		final package = await _reader.read(command.filePath);
		final savedAudio = <AudioRef>[];
		try {
			return await _unitOfWork.run(() async {
				final deck = await _resolveTargetDeck(command, package.deckName);
				final job = ImportJob.start(
					id: ImportJobId(_ids.newId()),
					fileName: _baseName(command.filePath),
					targetDeckId: deck.id,
					duplicatePolicy: command.duplicatePolicy,
				);
				await _importNotes(package, command, deck.id, job, savedAudio);
				final report = job.complete(_clock.now());
				await _eventBus.publishAll(job.pullDomainEvents());
				return report;
			});
		} catch (_) {
			await _media.deleteAudio(savedAudio);
			rethrow;
		} finally {
			await package.dispose();
		}
	}

	Future<void> _importNotes(
		AnkiPackage package,
		ImportApkgCommand command,
		DeckId deckId,
		ImportJob job,
		List<AudioRef> savedAudio,
	) async {
		final mapping = command.mapping;
		final headwordIndex = await _cards.findHeadwordIndex(deckId);
		final pending = <CardId, Card>{};

		var processed = 0;
		for (final note in package.notes) {
			if (++processed % yieldInterval == 0) {
				await Future<void>.delayed(Duration.zero);
			}
			final mapped = _mapper.map(note, mapping);
			if (!mapped.isSuccess) {
				job.recordFailed(note.noteId, mapped.failureKind!, mapped.failureReason!);
				continue;
			}
			final content = mapped.content!;
			final existingId = headwordIndex[content.headwordKey];
			if (existingId != null && command.duplicatePolicy == DuplicatePolicy.skip) {
				job.recordSkipped();
				continue;
			}

			final Card card;
			if (existingId != null) {
				card = pending[existingId] ?? (await _cards.findById(existingId))!;
			} else {
				card = Card.createNew(id: CardId(_ids.newId()), deckId: deckId, content: content);
				headwordIndex[content.headwordKey] = card.id;
			}

			final audio = await _importAudio(package, deckId, card.id, mapped.audioFileName);
			// Only new cards' files are removed on rollback: an overwritten card's
			// file path may already be referenced by its pre-import content.
			if (audio != null && existingId == null) {
				savedAudio.add(audio);
			}
			// Overwrite keeps existing audio when the note has none.
			card.editContent(content.withAudioRef(audio ?? (existingId != null ? card.content.audioRef : null)));
			pending[card.id] = card;
			job.recordImported();

			if (pending.length >= saveBatchSize) {
				await _cards.saveAll(pending.values.toList());
				pending.clear();
			}
		}
		if (pending.isNotEmpty) {
			await _cards.saveAll(pending.values.toList());
		}
	}

	/// Copies the note's audio into app storage. Missing, unsupported or
	/// broken audio never fails the note; running out of storage does.
	Future<AudioRef?> _importAudio(AnkiPackage package, DeckId deckId, CardId cardId, String? fileName) async {
		if (fileName == null || AudioFormats.extensionOf(fileName) == null) {
			return null;
		}
		final sourcePath = await package.extractMedia(fileName);
		if (sourcePath == null) {
			return null;
		}
		try {
			return await _media.saveAudio(
				deckId: deckId,
				cardId: cardId,
				sourcePath: sourcePath,
				originalFileName: fileName,
			);
		} on StorageFullException {
			rethrow;
		} on ArgumentError {
			return null;
		}
	}

	Future<Deck> _resolveTargetDeck(ImportApkgCommand command, String packageDeckName) async {
		final targetId = command.targetDeckId;
		if (targetId != null) {
			final deck = await _decks.findById(targetId);
			if (deck == null) {
				throw DeckNotFoundException('Deck ${targetId.value} not found');
			}
			if (!deck.isContentEditable) {
				throw DeckNotEditableException('Deck ${targetId.value} is read-only');
			}
			return deck;
		}
		final deck = Deck.createImported(
			id: DeckId(_ids.newId()),
			name: command.newDeckName ?? _safeDeckName(packageDeckName),
		);
		await _decks.save(deck);
		return deck;
	}

	static String _safeDeckName(String name) {
		final trimmed = name.trim();
		if (trimmed.isEmpty) {
			return fallbackDeckName;
		}
		return trimmed.length > Deck.maxNameLength ? trimmed.substring(0, Deck.maxNameLength) : trimmed;
	}

	static String _baseName(String path) {
		final separator = path.lastIndexOf(RegExp(r'[/\\]'));
		return separator < 0 ? path : path.substring(separator + 1);
	}
}
