import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import 'app_database.dart';

/// Drift implementation of [CardRepository].
final class DriftCardRepository implements CardRepository {
	DriftCardRepository(this._db);

	final AppDatabase _db;

	$CardsTable get _cards => _db.cards;

	@override
	Future<Card?> findById(CardId id) async {
		final row = await (_db.select(_cards)..where((t) => t.id.equals(id.value))).getSingleOrNull();
		return row == null ? null : _toDomain(row);
	}

	@override
	Future<List<Card>> findDue(DeckId? deckId, DateTime before, int limit) async {
		final query = _db.select(_cards)
			..where((t) => _inDeck(t, deckId) & _isLearned(t) & _dueBefore(t, before))
			..orderBy([(t) => OrderingTerm.asc(t.dueAt)])
			..limit(limit);
		return (await query.get()).map(_toDomain).toList();
	}

	@override
	Future<List<Card>> findNew(DeckId? deckId, int limit) async {
		final query = _db.select(_cards)
			..where((t) => _inDeck(t, deckId) & t.state.equalsValue(CardState.newCard))
			// Upserts keep the rowid, so rowid reflects creation order.
			..orderBy([(_) => OrderingTerm.asc(const CustomExpression<int>('rowid'))])
			..limit(limit);
		return (await query.get()).map(_toDomain).toList();
	}

	@override
	Future<List<Card>> findLearned(DeckId deckId, int limit) async {
		final query = _db.select(_cards)
			..where((t) => _inDeck(t, deckId) & _isLearned(t))
			..orderBy([(t) => OrderingTerm.asc(t.dueAt)])
			..limit(limit);
		return (await query.get()).map(_toDomain).toList();
	}

	@override
	Future<int> countNewIntroducedOn(StudyDay day) async {
		final logs = _db.reviewLogs;
		final count = logs.id.count();
		final query = _db.selectOnly(logs)
			..addColumns([count])
			..where(
				logs.stateBefore.equalsValue(CardState.newCard) &
					logs.affectsSchedule.equals(true) &
					logs.reviewedAt.isBiggerOrEqualValue(_micros(day.startsAt)) &
					logs.reviewedAt.isSmallerThanValue(_micros(day.endsAt)),
			);
		return (await query.getSingle()).read(count) ?? 0;
	}

	@override
	Future<int> countDue(DeckId? deckId, DateTime before) async {
		final count = _cards.id.count();
		final query = _db.selectOnly(_cards)
			..addColumns([count])
			..where(_inDeck(_cards, deckId) & _isLearned(_cards) & _dueBefore(_cards, before));
		return (await query.getSingle()).read(count) ?? 0;
	}

	@override
	Future<Map<String, CardId>> findHeadwordIndex(DeckId deckId) async {
		final query = _db.selectOnly(_cards)
			..addColumns([_cards.id, _cards.headwordKey])
			..where(_cards.deckId.equals(deckId.value));
		return {
			for (final row in await query.get()) row.read(_cards.headwordKey)!: CardId(row.read(_cards.id)!),
		};
	}

	@override
	Future<List<Card>> findByDeck(DeckId deckId, {String? query, required int offset, required int limit}) async {
		final prefix = query == null ? '' : WordContent.normalizeHeadwordKey(query);
		final select = _db.select(_cards)
			..where((t) {
				final inDeck = t.deckId.equals(deckId.value);
				// substr comparison instead of LIKE: user input needs no escaping.
				return prefix.isEmpty ? inDeck : inDeck & t.headwordKey.substr(1, prefix.length).equals(prefix);
			})
			..orderBy([(_) => OrderingTerm.asc(const CustomExpression<int>('rowid'))])
			..limit(limit, offset: offset);
		return (await select.get()).map(_toDomain).toList();
	}

	@override
	Future<void> delete(CardId id) async {
		await (_db.delete(_cards)..where((t) => t.id.equals(id.value))).go();
	}

	@override
	Future<void> save(Card card) async {
		await _db.into(_cards).insertOnConflictUpdate(_toCompanion(card));
	}

	@override
	Future<void> saveAll(List<Card> cards) async {
		await _db.batch((batch) => batch.insertAllOnConflictUpdate(_cards, cards.map(_toCompanion).toList()));
	}

	static int _micros(DateTime value) => const UtcMicrosConverter().toSql(value);

	static Expression<bool> _inDeck($CardsTable t, DeckId? deckId) =>
		deckId == null ? const Constant(true) : t.deckId.equals(deckId.value);

	static Expression<bool> _isLearned($CardsTable t) => t.state.equalsValue(CardState.newCard).not();

	static Expression<bool> _dueBefore($CardsTable t, DateTime before) =>
		t.dueAt.isSmallerThanValue(_micros(before));

	static CardsCompanion _toCompanion(Card card) {
		final content = card.content;
		final memory = card.memory;
		return CardsCompanion(
			id: Value(card.id.value),
			deckId: Value(card.deckId.value),
			headword: Value(content.headword),
			headwordKey: Value(content.headwordKey),
			meaningZh: Value(content.meaningZh),
			partOfSpeech: Value(content.partOfSpeech),
			phonetic: Value(content.phonetic),
			exampleSentence: Value(content.exampleSentence),
			audioRef: Value(content.audioRef?.path),
			state: Value(card.state),
			learningStep: Value(card.learningStep),
			stability: Value(memory?.stability),
			difficulty: Value(memory?.difficulty),
			lastReviewedAt: Value(memory?.lastReviewedAt),
			dueAt: Value(card.dueAt),
			scheduledDays: Value(card.scheduledDays),
			reps: Value(card.reps),
			lapses: Value(card.lapses),
		);
	}

	/// Rehydrates through [Card.restore], which re-validates invariants, so a
	/// corrupted row surfaces as an error instead of an inconsistent card.
	static Card _toDomain(CardRow row) {
		return Card.restore(
			id: CardId(row.id),
			deckId: DeckId(row.deckId),
			content: WordContent(
				headword: row.headword,
				meaningZh: row.meaningZh,
				partOfSpeech: row.partOfSpeech,
				phonetic: row.phonetic,
				exampleSentence: row.exampleSentence,
				audioRef: row.audioRef == null ? null : AudioRef(row.audioRef!),
			),
			state: row.state,
			memory: _memoryOf(row),
			dueAt: row.dueAt,
			learningStep: row.learningStep,
			scheduledDays: row.scheduledDays,
			reps: row.reps,
			lapses: row.lapses,
		);
	}

	static MemoryState? _memoryOf(CardRow row) {
		final stability = row.stability;
		final difficulty = row.difficulty;
		final lastReviewedAt = row.lastReviewedAt;
		if (stability == null && difficulty == null && lastReviewedAt == null) {
			return null;
		}
		if (stability == null || difficulty == null || lastReviewedAt == null) {
			throw ArgumentError('Card ${row.id} has a partially stored memory state');
		}
		return MemoryState(stability: stability, difficulty: difficulty, lastReviewedAt: lastReviewedAt);
	}
}
