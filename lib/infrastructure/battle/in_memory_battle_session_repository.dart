import '../../domain/domain.dart';

/// Battles in progress live only in memory (OOD 2.4).
final class InMemoryBattleSessionRepository implements BattleSessionRepository {
	final Map<BattleSessionId, BattleSession> _sessions = <BattleSessionId, BattleSession>{};

	@override
	Future<BattleSession?> findById(BattleSessionId id) async => _sessions[id];

	@override
	Future<void> save(BattleSession session) async {
		_sessions[session.id] = session;
	}

	@override
	Future<void> remove(BattleSessionId id) async {
		_sessions.remove(id);
	}
}
