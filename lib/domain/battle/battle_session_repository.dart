import 'battle_session.dart';

/// Holds battles in progress. In-memory in production: a battle interrupted
/// by closing the app is discarded (its answers are already logged).
abstract interface class BattleSessionRepository {
	Future<BattleSession?> findById(BattleSessionId id);

	Future<void> save(BattleSession session);

	Future<void> remove(BattleSessionId id);
}
