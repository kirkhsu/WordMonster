/// Experience rewards (BR-07, Q-I defaults; tune later).
final class ExpPolicy {
	const ExpPolicy({
		required this.perCorrectAnswer,
		required this.perWrongAnswer,
		required this.battleWon,
		required this.battleNotWon,
		required this.dailyQueueCompleted,
		required this.monsterExpOnWin,
	});

	/// Defaults agreed in OOD 2.5.
	static const ExpPolicy defaults = ExpPolicy(
		perCorrectAnswer: 2,
		perWrongAnswer: 1,
		battleWon: 20,
		battleNotWon: 5,
		dailyQueueCompleted: 10,
		monsterExpOnWin: 10,
	);

	final int perCorrectAnswer;

	/// Rewards effort, so a wrong answer still earns a little.
	final int perWrongAnswer;
	final int battleWon;
	final int battleNotWon;
	final int dailyQueueCompleted;

	/// Exp an already-owned monster gains when it is defeated again (BR-08).
	final int monsterExpOnWin;
}
