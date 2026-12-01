/// Generates unique identifiers for new aggregates.
abstract interface class IdGenerator {
	/// Returns a new id containing only `[0-9a-f]`, safe for file names.
	String newId();
}
