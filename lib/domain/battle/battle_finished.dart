import '../monster/monster_species.dart';
import '../shared/domain_event.dart';
import '../shared/study_day.dart';
import 'battle_session.dart';

/// Raised once when a battle ends (won, lost or escaped).
final class BattleFinished extends DomainEvent {
	const BattleFinished({
		required this.sessionId,
		required this.result,
		required this.enemySpeciesId,
		required this.correctCount,
		required this.questionCount,
		required this.studyDay,
		required super.occurredAt,
	});

	final BattleSessionId sessionId;
	final BattleStatus result;
	final SpeciesId enemySpeciesId;
	final int correctCount;

	/// Questions actually answered.
	final int questionCount;
	final StudyDay studyDay;
}
