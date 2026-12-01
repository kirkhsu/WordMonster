/// Source of the current time, abstracted for deterministic tests.
abstract interface class Clock {
	/// Returns the current local time.
	DateTime now();
}
