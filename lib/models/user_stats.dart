class UserStats {
  final int roundsPlayed;
  final int wins;
  final int losses;
  final int draws;
  final double totalEarnings;
  final double winPercentage;

  UserStats({
    required this.roundsPlayed,
    required this.wins,
    required this.losses,
    required this.draws,
    required this.totalEarnings,
    required this.winPercentage,
  });
}