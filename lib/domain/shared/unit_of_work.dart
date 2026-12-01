/// Runs repository calls in a single database transaction (BR-02, NFR-03).
abstract interface class UnitOfWork {
	/// Commits only if [action] completes normally; any thrown error rolls back
	/// every write made inside [action] (including event handler writes) and
	/// is rethrown to the caller.
	Future<T> run<T>(Future<T> Function() action);
}
