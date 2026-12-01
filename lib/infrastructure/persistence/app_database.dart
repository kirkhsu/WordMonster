import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import 'persistence_errors.dart';

part 'app_database.g.dart';

/// Stores DateTime as UTC microseconds since epoch.
///
/// Drift's default stores whole seconds, which would break LogId round trips
/// (microsecond based) and sub-second learning-step ordering. Values are
/// returned in local time, like the rest of the domain.
class UtcMicrosConverter extends TypeConverter<DateTime, int> {
	const UtcMicrosConverter();

	@override
	DateTime fromSql(int fromDb) => DateTime.fromMicrosecondsSinceEpoch(fromDb, isUtc: true).toLocal();

	@override
	int toSql(DateTime value) => value.toUtc().microsecondsSinceEpoch;
}

/// Schema of the Deck aggregate (FR-01).
@DataClassName('DeckRow')
class Decks extends Table {
	TextColumn get id => text()();
	TextColumn get name => text()();
	TextColumn get source => textEnum<DeckSource>()();
	TextColumn get builtInVersion => text().nullable()();

	@override
	Set<Column<Object>> get primaryKey => {id};
}

/// Schema of the Card aggregate (FR-01, FR-04).
@DataClassName('CardRow')
@TableIndex(name: 'idx_cards_deck_state_due', columns: {#deckId, #state, #dueAt})
@TableIndex(name: 'idx_cards_deck_headword_key', columns: {#deckId, #headwordKey})
class Cards extends Table {
	TextColumn get id => text()();
	TextColumn get deckId => text().references(Decks, #id, onDelete: KeyAction.cascade)();
	TextColumn get headword => text()();

	/// Lower-cased headword for case-insensitive duplicate checks (BR-10).
	TextColumn get headwordKey => text()();
	TextColumn get meaningZh => text()();
	TextColumn get partOfSpeech => text().nullable()();
	TextColumn get phonetic => text().nullable()();
	TextColumn get exampleSentence => text().nullable()();
	TextColumn get audioRef => text().nullable()();
	TextColumn get state => textEnum<CardState>()();
	IntColumn get learningStep => integer().nullable()();
	RealColumn get stability => real().nullable()();
	RealColumn get difficulty => real().nullable()();
	IntColumn get lastReviewedAt => integer().map(const UtcMicrosConverter()).nullable()();
	IntColumn get dueAt => integer().map(const UtcMicrosConverter()).nullable()();
	IntColumn get scheduledDays => integer()();
	IntColumn get reps => integer()();
	IntColumn get lapses => integer()();

	@override
	Set<Column<Object>> get primaryKey => {id};
}

/// Append-only review history (BR-02).
@DataClassName('ReviewLogRow')
@TableIndex(name: 'idx_review_logs_card_time', columns: {#cardId, #reviewedAt})
@TableIndex(name: 'idx_review_logs_time', columns: {#reviewedAt})
class ReviewLogs extends Table {
	TextColumn get id => text()();
	TextColumn get cardId => text().references(Cards, #id, onDelete: KeyAction.cascade)();
	TextColumn get rating => textEnum<Rating>()();
	TextColumn get source => textEnum<ReviewSource>()();
	IntColumn get reviewedAt => integer().map(const UtcMicrosConverter())();
	TextColumn get stateBefore => textEnum<CardState>()();
	IntColumn get scheduledDays => integer()();
	BoolColumn get affectsSchedule => boolean()();

	@override
	Set<Column<Object>> get primaryKey => {id};
}

/// Collected monsters (E-09/E-10). Levels are derived from exp, not stored.
@DataClassName('OwnedMonsterRow')
class OwnedMonsters extends Table {
	TextColumn get speciesId => text()();
	IntColumn get exp => integer()();
	IntColumn get capturedAt => integer().map(const UtcMicrosConverter())();

	@override
	Set<Column<Object>> get primaryKey => {speciesId};
}

/// Learner totals (E-11): one row per learner.
@DataClassName('LearnerProgressRow')
class LearnerProgressTable extends Table {
	@override
	String get tableName => 'learner_progress';

	TextColumn get id => text()();
	IntColumn get totalExp => integer()();
	IntColumn get streakCurrent => integer()();
	IntColumn get streakLongest => integer()();

	/// `YYYY-MM-DD` of the last study day, null before the first review.
	TextColumn get streakLastDay => text().nullable()();

	@override
	Set<Column<Object>> get primaryKey => {id};
}

/// Activity per study day (E-12), keyed by `YYYY-MM-DD` (sorts by date).
@DataClassName('DailyActivityRow')
class DailyActivities extends Table {
	TextColumn get day => text()();
	IntColumn get reviewCount => integer()();
	IntColumn get newCardCount => integer()();
	IntColumn get battleCount => integer()();
	IntColumn get correctCount => integer()();
	BoolColumn get dailyQueueCompleted => boolean()();

	@override
	Set<Column<Object>> get primaryKey => {day};
}

/// The single learner and its study settings.
@DataClassName('LearnerRow')
class Learners extends Table {
	TextColumn get id => text()();
	TextColumn get displayName => text()();
	IntColumn get dailyNewLimit => integer()();
	RealColumn get desiredRetention => real()();
	IntColumn get reminderHour => integer()();
	IntColumn get reminderMinute => integer()();
	IntColumn get weakWindowSize => integer()();
	RealColumn get weakThreshold => real()();

	/// Added in schema version 2 (FR-13).
	BoolColumn get reminderEnabled => boolean().withDefault(const Constant(false))();

	@override
	Set<Column<Object>> get primaryKey => {id};
}

/// Drift database.
///
/// Schema history (every change needs a step in [migration]):
/// - v1: decks, cards, review_logs, learners, owned_monsters,
///   learner_progress, daily_activities
/// - v2: learners.reminder_enabled
///
/// Every statement goes through [PersistenceErrorInterceptor], so callers see
/// PersistenceException / StorageFullException instead of raw SQLite errors.
@DriftDatabase(tables: [Decks, Cards, ReviewLogs, Learners, OwnedMonsters, LearnerProgressTable, DailyActivities])
class AppDatabase extends _$AppDatabase {
	AppDatabase(QueryExecutor executor) : super(executor.interceptWith(PersistenceErrorInterceptor()));

	@override
	int get schemaVersion => 2;

	@override
	MigrationStrategy get migration => MigrationStrategy(
		onUpgrade: (migrator, from, to) async {
			if (from < 2) {
				await migrator.addColumn(learners, learners.reminderEnabled);
			}
		},
		beforeOpen: (details) async {
			// Required for ON DELETE CASCADE: deck -> cards -> review logs (Q-F).
			await customStatement('PRAGMA foreign_keys = ON');
		},
	);
}
