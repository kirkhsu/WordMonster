import '../shared/study_day.dart';
import 'learner_progress.dart';

abstract interface class LearnerProgressRepository {
	/// Progress with the activity of [day]; initial values when nothing has
	/// been stored yet. Never returns null.
	Future<LearnerProgress> load(StudyDay day);

	/// Upserts the totals and the loaded day's activity. Call inside a UnitOfWork.
	Future<void> save(LearnerProgress progress);
}
