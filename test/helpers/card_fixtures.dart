import 'package:word_monster/domain/domain.dart';

const DeckId testDeckId = DeckId('deck-1');

WordContent sampleContent({String headword = 'monster'}) =>
	WordContent(headword: headword, meaningZh: '怪獸');

Card newTestCard({String id = 'card-1', DeckId deckId = testDeckId, String headword = 'monster'}) =>
	Card.createNew(
		id: CardId(id),
		deckId: deckId,
		content: sampleContent(headword: headword),
	);

Card reviewTestCard({
	String id = 'card-1',
	DeckId deckId = testDeckId,
	required DateTime dueAt,
	int scheduledDays = 10,
	CardState state = CardState.review,
}) {
	return Card.restore(
		id: CardId(id),
		deckId: deckId,
		content: sampleContent(),
		state: state,
		memory: MemoryState(
			stability: 10,
			difficulty: 5,
			lastReviewedAt: dueAt.subtract(Duration(days: scheduledDays)),
		),
		dueAt: dueAt,
		learningStep: state.usesLearningSteps ? 0 : null,
		scheduledDays: scheduledDays,
		reps: 3,
		lapses: 0,
	);
}

ReviewLog testLog(
	String cardId,
	Rating rating,
	DateTime reviewedAt, {
	CardState stateBefore = CardState.review,
	bool affectsSchedule = true,
	ReviewSource source = ReviewSource.study,
}) =>
	ReviewLog(
		id: LogId.of(CardId(cardId), reviewedAt),
		cardId: CardId(cardId),
		rating: rating,
		source: source,
		reviewedAt: reviewedAt,
		stateBefore: stateBefore,
		scheduledDays: 1,
		affectsSchedule: affectsSchedule,
	);

/// A learned (review-state) card with its own headword and meaning, for
/// battle tests that need distinct answer options.
Card learnedWord(
	String headword,
	String meaning, {
	DeckId deckId = testDeckId,
	DateTime? dueAt,
}) {
	final due = dueAt ?? DateTime(2026, 12, 20);
	return Card.restore(
		id: CardId('card-$headword'),
		deckId: deckId,
		content: WordContent(headword: headword, meaningZh: meaning),
		state: CardState.review,
		memory: MemoryState(stability: 10, difficulty: 5, lastReviewedAt: due.subtract(const Duration(days: 10))),
		dueAt: due,
		learningStep: null,
		scheduledDays: 10,
		reps: 3,
		lapses: 0,
	);
}

/// Ten learned words with distinct meanings.
List<Card> learnedWords({DeckId deckId = testDeckId, DateTime? dueAt}) => [
	for (final (word, meaning) in const [
		('abandon', '放棄'),
		('abate', '減輕'),
		('abhor', '憎惡'),
		('abide', '遵守'),
		('abject', '悲慘的'),
		('abolish', '廢除'),
		('abridge', '刪節'),
		('abrupt', '突然的'),
		('absorb', '吸收'),
		('abstain', '戒絕'),
	])
		learnedWord(word, meaning, deckId: deckId, dueAt: dueAt),
];
