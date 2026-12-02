import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:word_monster/application/ports/id_generator.dart';
import 'package:word_monster/application/ports/pronunciation_player.dart';
import 'package:word_monster/application/ports/reminder_scheduler.dart';
import 'package:word_monster/domain/domain.dart';
import 'package:word_monster/infrastructure/persistence/app_database.dart';

/// Clock whose time is set by the test.
final class FixedClock implements Clock {
	FixedClock(this.current);

	DateTime current;

	@override
	DateTime now() => current;
}

/// Records every event it receives; optionally fails to test rollbacks.
final class RecordingHandler<E extends DomainEvent> implements EventHandler<E> {
	RecordingHandler({this.failWith});

	final Object? failWith;
	final List<E> received = <E>[];

	@override
	Future<void> handle(E event) async {
		received.add(event);
		final error = failWith;
		if (error != null) {
			throw error;
		}
	}
}

/// Decks every test database starts with, so card fixtures satisfy the
/// cards -> decks foreign key.
const List<String> seededDeckIds = ['deck-1', 'deck-2'];

/// Fresh unencrypted in-memory database (encryption is covered separately).
AppDatabase newTestDatabase({bool seedDecks = true}) => _TestAppDatabase(seedDecks: seedDecks);

final class _TestAppDatabase extends AppDatabase {
	_TestAppDatabase({required this.seedDecks}) : super(NativeDatabase.memory());

	final bool seedDecks;

	@override
	MigrationStrategy get migration {
		final production = super.migration;
		return MigrationStrategy(
			onCreate: (migrator) async {
				await migrator.createAll();
				if (seedDecks) {
					for (final id in seededDeckIds) {
						await into(decks).insert(DecksCompanion.insert(id: id, name: id, source: DeckSource.userCreated));
					}
				}
			},
			beforeOpen: production.beforeOpen,
		);
	}
}

/// Deterministic ids: id-1, id-2, ...
final class SequentialIdGenerator implements IdGenerator {
	var _next = 1;

	@override
	String newId() => 'id-${_next++}';
}

/// Records pronounced words; returns a configurable result.
final class FakePronunciationPlayer implements PronunciationPlayer {
	PronunciationResult result = PronunciationResult.playedAudio;
	final List<String> pronounced = <String>[];

	@override
	Future<PronunciationResult> pronounce(WordContent content) async {
		pronounced.add(content.headword);
		return result;
	}

	@override
	Future<PronunciationResult> speakExample(WordContent content) async {
		pronounced.add('example:${content.exampleSentence}');
		return result;
	}
}

/// Records reminder calls; support and permission are configurable.
final class FakeReminderScheduler implements ReminderScheduler {
	FakeReminderScheduler({this.isSupported = true, this.grantPermission = true});

	@override
	final bool isSupported;
	bool grantPermission;
	ReminderTime? scheduledAt;
	String? scheduledBody;
	int cancelCount = 0;

	@override
	Future<bool> requestPermission() async => grantPermission;

	@override
	Future<void> scheduleDaily(ReminderTime time, {required String title, required String body}) async {
		scheduledAt = time;
		scheduledBody = body;
	}

	@override
	Future<void> cancel() async {
		scheduledAt = null;
		cancelCount++;
	}
}
