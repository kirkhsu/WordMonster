import '../../domain/domain.dart';
import 'app_database.dart';

/// [UnitOfWork] backed by a drift transaction. Drift transactions are
/// zone-scoped, so every repository using the same [AppDatabase] inside
/// [run] joins the transaction automatically; nested calls become savepoints.
final class DriftUnitOfWork implements UnitOfWork {
	DriftUnitOfWork(this._db);

	final AppDatabase _db;

	@override
	Future<T> run<T>(Future<T> Function() action) => _db.transaction(action);
}
