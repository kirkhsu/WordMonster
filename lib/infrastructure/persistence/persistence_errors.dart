import 'package:drift/drift.dart';
// DriftRemoteException is the only carrier of errors raised in the database
// background isolate (NativeDatabase.createInBackground); it is exported only
// from this library, which drift marks experimental. Re-check on upgrades.
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import '../../application/ports/infrastructure_exception.dart';

/// SQLite primary result code for "database or disk is full".
const int sqliteFull = 13;

/// Translates database failures into the application's infrastructure
/// exceptions (OOD 4.2): SQLITE_FULL -> [StorageFullException], any other
/// SQLite failure -> [PersistenceException]. Errors from the background
/// isolate arrive wrapped in [DriftRemoteException] and are unwrapped first.
///
/// Messages carry only the result code and the operation, never SQL
/// arguments, because those can contain the learner's words.
/// Non-database errors are returned unchanged.
Object translatePersistenceError(Object error, String operation) {
	final cause = error is DriftRemoteException ? error.remoteCause : error;
	if (cause is InfrastructureException) {
		return cause;
	}
	if (cause is SqliteException) {
		if (cause.resultCode == sqliteFull) {
			return StorageFullException('Database is full during $operation');
		}
		return PersistenceException('SQLite error ${cause.extendedResultCode} during $operation');
	}
	return error;
}

/// Applies [translatePersistenceError] to every statement, so reads outside
/// a UnitOfWork are covered as well as transactional writes.
final class PersistenceErrorInterceptor extends QueryInterceptor {
	PersistenceErrorInterceptor();

	Future<T> _guard<T>(String operation, Future<T> Function() run) async {
		try {
			return await run();
		} on Object catch (error, stackTrace) {
			final translated = translatePersistenceError(error, operation);
			if (identical(translated, error)) {
				rethrow;
			}
			Error.throwWithStackTrace(translated, stackTrace);
		}
	}

	@override
	Future<bool> ensureOpen(QueryExecutor executor, QueryExecutorUser user) =>
		_guard('open', () => super.ensureOpen(executor, user));

	@override
	Future<void> commitTransaction(TransactionExecutor inner) =>
		_guard('commit', () => super.commitTransaction(inner));

	@override
	Future<void> runBatched(QueryExecutor executor, BatchedStatements statements) =>
		_guard('batch', () => super.runBatched(executor, statements));

	@override
	Future<void> runCustom(QueryExecutor executor, String statement, List<Object?> args) =>
		_guard('statement', () => super.runCustom(executor, statement, args));

	@override
	Future<int> runInsert(QueryExecutor executor, String statement, List<Object?> args) =>
		_guard('insert', () => super.runInsert(executor, statement, args));

	@override
	Future<int> runUpdate(QueryExecutor executor, String statement, List<Object?> args) =>
		_guard('update', () => super.runUpdate(executor, statement, args));

	@override
	Future<int> runDelete(QueryExecutor executor, String statement, List<Object?> args) =>
		_guard('delete', () => super.runDelete(executor, statement, args));

	@override
	Future<List<Map<String, Object?>>> runSelect(QueryExecutor executor, String statement, List<Object?> args) =>
		_guard('select', () => super.runSelect(executor, statement, args));
}
