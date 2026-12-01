import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import 'app_database.dart';

/// Drift implementation of [ReviewLogRepository] (append-only).
final class DriftReviewLogRepository implements ReviewLogRepository {
	DriftReviewLogRepository(this._db);

	final AppDatabase _db;

	@override
	Future<void> append(ReviewLog log) async {
		// Plain insert: a duplicate id is a programming error and must fail.
		await _db.into(_db.reviewLogs).insert(_toCompanion(log));
	}

	@override
	Future<void> appendAll(List<ReviewLog> logs) async {
		await _db.batch((batch) => batch.insertAll(_db.reviewLogs, logs.map(_toCompanion).toList()));
	}

	static ReviewLogsCompanion _toCompanion(ReviewLog log) => ReviewLogsCompanion.insert(
		id: log.id.value,
		cardId: log.cardId.value,
		rating: log.rating,
		source: log.source,
		reviewedAt: log.reviewedAt,
		stateBefore: log.stateBefore,
		scheduledDays: log.scheduledDays,
		affectsSchedule: log.affectsSchedule,
	);

	@override
	Future<List<CardLogHistory>> findRecentHistories(DeckId? deckId, int windowSize) async {
		if (windowSize <= 0) {
			throw ArgumentError.value(windowSize, 'windowSize', 'must be positive');
		}
		// Window function keeps the newest N logs per card in a single query.
		final rows = await _db.customSelect(
			'SELECT * FROM ('
			'  SELECT l.*, ROW_NUMBER() OVER ('
			'    PARTITION BY l.card_id ORDER BY l.reviewed_at DESC'
			'  ) AS rn'
			'  FROM review_logs l'
			'  JOIN cards c ON c.id = l.card_id'
			'  WHERE (?1 IS NULL OR c.deck_id = ?1)'
			') WHERE rn <= ?2'
			' ORDER BY card_id, reviewed_at DESC',
			variables: [Variable<String>(deckId?.value), Variable<int>(windowSize)],
			readsFrom: {_db.reviewLogs, _db.cards},
		).get();

		final grouped = <String, List<ReviewLog>>{};
		for (final row in rows) {
			final logRow = _db.reviewLogs.map(row.data);
			grouped.putIfAbsent(logRow.cardId, () => <ReviewLog>[]).add(_toDomain(logRow));
		}
		return [
			for (final entry in grouped.entries)
				CardLogHistory(cardId: CardId(entry.key), logs: entry.value),
		];
	}

	static ReviewLog _toDomain(ReviewLogRow row) => ReviewLog(
		id: LogId(row.id),
		cardId: CardId(row.cardId),
		rating: row.rating,
		source: row.source,
		reviewedAt: row.reviewedAt,
		stateBefore: row.stateBefore,
		scheduledDays: row.scheduledDays,
		affectsSchedule: row.affectsSchedule,
	);
}
