import '../srs/card_state.dart';

/// Mastery bucket used by progress statistics (FR-09).
///
/// `newCard` stands for OOA "New" because `new` is a reserved word in Dart.
enum MasteryLevel {
	newCard,
	learning,
	young,
	mature;

	/// Cards whose current interval reaches this many days are Mature.
	static const int matureIntervalDays = 21;

	static MasteryLevel from(CardState state, int scheduledDays) => switch (state) {
		CardState.newCard => MasteryLevel.newCard,
		CardState.learning || CardState.relearning => MasteryLevel.learning,
		CardState.review =>
			scheduledDays >= matureIntervalDays ? MasteryLevel.mature : MasteryLevel.young,
	};
}
