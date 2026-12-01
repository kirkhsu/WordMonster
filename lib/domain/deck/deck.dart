import '../shared/domain_exception.dart';
import '../shared/ids.dart';

/// Origin of a deck.
enum DeckSource {
	builtIn,
	ankiImport,
	userCreated,
}

/// A named collection of cards (E-02). Cards are a separate aggregate and
/// reference their deck by id, because a deck may hold thousands of cards.
///
/// Invariants: name is 1..[maxNameLength] characters after trimming;
/// [builtInVersion] is set if and only if [source] is builtIn.
final class Deck {
	Deck._({
		required this.id,
		required String name,
		required this.source,
		required this.builtInVersion,
	}) : _name = name;

	factory Deck.createUserDeck({required DeckId id, required String name}) =>
		Deck._(id: id, name: validName(name), source: DeckSource.userCreated, builtInVersion: null);

	factory Deck.createImported({required DeckId id, required String name}) =>
		Deck._(id: id, name: validName(name), source: DeckSource.ankiImport, builtInVersion: null);

	factory Deck.createBuiltIn({required DeckId id, required String name, required String version}) =>
		Deck._(id: id, name: validName(name), source: DeckSource.builtIn, builtInVersion: version);

	/// Rehydrates a deck from persistence, re-validating invariants.
	factory Deck.restore({
		required DeckId id,
		required String name,
		required DeckSource source,
		required String? builtInVersion,
	}) {
		if ((source == DeckSource.builtIn) != (builtInVersion != null)) {
			throw ArgumentError('builtInVersion must be set if and only if the deck is built in');
		}
		return Deck._(id: id, name: validName(name), source: source, builtInVersion: builtInVersion);
	}

	static const int maxNameLength = 100;

	final DeckId id;
	final DeckSource source;
	final String? builtInVersion;
	String _name;

	String get name => _name;

	/// BR-11: built-in deck content is read-only.
	bool get isContentEditable => source != DeckSource.builtIn;

	void rename(String name) {
		_name = validName(name);
	}

	/// Throws [InvalidDeckNameException] for blank or overlong names.
	static String validName(String name) {
		final trimmed = name.trim();
		if (trimmed.isEmpty) {
			throw const InvalidDeckNameException('deck name must not be blank');
		}
		if (trimmed.length > maxNameLength) {
			throw const InvalidDeckNameException('deck name exceeds $maxNameLength characters');
		}
		return trimmed;
	}
}
