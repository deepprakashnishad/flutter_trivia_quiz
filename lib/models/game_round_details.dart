import 'game_data.dart';
import 'game_round.dart';

class GameRoundDetails {
  final GameRound round;
  final dynamic gameData; // Type varies by game type

  GameRoundDetails({required this.round, required this.gameData});

  factory GameRoundDetails.fromJson(Map<String, dynamic> json) {
    final round = GameRound.fromJson(json);
    dynamic gameData;

    switch (round.type) {
      case GameType.trivia:
        gameData = TriviaGameData.fromJson(json['gameData']);
        break;
      case GameType.fastClick:
        gameData = FastClickGameData.fromJson(json['gameData']);
        break;
    // Handle other game types
      case GameType.typingChallenge:
        // TODO: Handle this case.
        throw UnimplementedError();
      case GameType.memoryGame:
        // TODO: Handle this case.
        throw UnimplementedError();
      case GameType.unknown:
      // TODO: Handle this case.
        throw UnimplementedError();
    }

    return GameRoundDetails(round: round, gameData: gameData);
  }
}