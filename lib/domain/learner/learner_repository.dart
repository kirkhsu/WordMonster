import 'learner.dart';

abstract interface class LearnerRepository {
	/// Returns the stored learner, or [Learner.createDefault] when none exists
	/// yet (first launch). Never returns null.
	Future<Learner> load();

	/// Upserts the learner. Must run inside a UnitOfWork when combined with
	/// other writes.
	Future<void> save(Learner learner);
}
