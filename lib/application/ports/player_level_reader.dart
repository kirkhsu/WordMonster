import '../../domain/domain.dart';

/// Read-only access to the learner's current level, used to choose enemies.
/// Implemented on top of LearnerProgress in step 5.
abstract interface class PlayerLevelReader {
	Future<PlayerLevel> currentLevel();
}
