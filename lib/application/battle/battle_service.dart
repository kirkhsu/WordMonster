import '../../domain/domain.dart';
import '../ports/id_generator.dart';
import '../ports/player_level_reader.dart';
import '../study/review_recorder.dart';

/// Monster battle use cases (FR-07, FR-08, US-03).
final class BattleService {
	BattleService({
		required DeckRepository decks,
		required CardRepository cards,
		required MonsterSpeciesRepository species,
		required BattleSessionRepository sessions,
		required PlayerLevelReader playerLevel,
		required BattleSessionFactory factory,
		required EnemySelector enemySelector,
		required ReviewRecorder recorder,
		required UnitOfWork unitOfWork,
		required DomainEventBus eventBus,
		required IdGenerator ids,
		required Clock clock,
		BattleRules rules = BattleRules.defaults,
	})  : _decks = decks,
			_cards = cards,
			_species = species,
			_sessions = sessions,
			_playerLevel = playerLevel,
			_factory = factory,
			_enemySelector = enemySelector,
			_recorder = recorder,
			_unitOfWork = unitOfWork,
			_eventBus = eventBus,
			_ids = ids,
			_clock = clock,
			_rules = rules;

	/// Upper bound of cards loaded as question / distractor candidates.
	static const int maxCandidates = 200;

	final DeckRepository _decks;
	final CardRepository _cards;
	final MonsterSpeciesRepository _species;
	final BattleSessionRepository _sessions;
	final PlayerLevelReader _playerLevel;
	final BattleSessionFactory _factory;
	final EnemySelector _enemySelector;
	final ReviewRecorder _recorder;
	final UnitOfWork _unitOfWork;
	final DomainEventBus _eventBus;
	final IdGenerator _ids;
	final Clock _clock;
	final BattleRules _rules;

	/// Throws DeckNotFoundException or InsufficientLearnedCardsException (BR-12).
	Future<BattleSession> startBattle(DeckId deckId) async {
		if (await _decks.findById(deckId) == null) {
			throw DeckNotFoundException('Deck ${deckId.value} not found');
		}
		final learned = await _cards.findLearned(deckId, maxCandidates);
		final fresh = await _cards.findNew(deckId, maxCandidates);
		final enemy = _enemySelector.select(await _species.findAll(), await _playerLevel.currentLevel());

		final session = _factory.create(
			id: BattleSessionId(_ids.newId()),
			deckId: deckId,
			learnedCards: learned,
			distractorPool: fresh,
			enemy: enemy,
			rules: _rules,
			now: _clock.now(),
		);
		await _sessions.save(session);
		return session;
	}

	/// Records the answer as a Battle review (correct = Good, wrong = Again;
	/// BR-04 decides whether it reschedules), then applies it to the battle.
	/// Everything runs in one transaction; BattleFinished handlers (collection,
	/// progress) join it. On any failure the battle is discarded.
	///
	/// Throws BattleNotInProgressException for an unknown or finished battle,
	/// RangeError for an invalid option index.
	Future<AnswerOutcome> answer(BattleSessionId id, int selectedIndex) async {
		final session = await _sessions.findById(id);
		if (session == null) {
			throw BattleNotInProgressException('Battle ${id.value} is not in progress');
		}
		final question = session.currentQuestion;
		// Validates the index before anything is written.
		final isCorrect = question.isCorrectIndex(selectedIndex);

		try {
			final outcome = await _unitOfWork.run(() async {
				await _recorder.record(question.cardId, isCorrect ? Rating.good : Rating.again, ReviewSource.battle);
				final outcome = session.answer(selectedIndex, _clock.now());
				await _eventBus.publishAll(session.pullDomainEvents());
				return outcome;
			});
			if (session.isFinished) {
				await _sessions.remove(id);
			}
			return outcome;
		} catch (_) {
			// The in-memory battle may be ahead of the rolled-back database.
			await _sessions.remove(id);
			rethrow;
		}
	}

	Future<BattleSession?> findSession(BattleSessionId id) => _sessions.findById(id);
}
