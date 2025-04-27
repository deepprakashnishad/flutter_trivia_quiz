import 'dart:convert';
import 'package:flash_trivia_quiz/utils/config.dart';
import 'package:http/http.dart' as http;
import '../models/game_round.dart';
import '../models/game_round_details.dart';

class GameRepository {
  final String? authToken;

  GameRepository({required this.authToken});

  Future<GameRound> getCurrentRound() async {
    final response = await http.get(
      Uri.parse(epTriviaGetCurrentRound),
      headers: {'Authorization': 'Bearer $authToken'},
    );

    if (response.statusCode == 200) {
      final parsedRes = json.decode(response.body);

      return GameRound.fromJson(parsedRes);
    } else {
      throw Exception('Failed to load current round');
    }
  }

  Future<Map<String, dynamic>> joinRound(String roundId, double betAmount) async {
    final response = await http.post(
      Uri.parse(epTriviaJoinRound),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'betAmount': betAmount,
        'roundId': roundId
      }),
    );

    if (response.statusCode != 200) {
      Map<String, dynamic> body = jsonDecode(response.body);
      throw Exception(body['message']);
    }
    return jsonDecode(response.body) ;
  }

  Future<Map<String, dynamic>> submitAnswers(String roundId, Map<String, dynamic> answers) async {
    final response = await http.post(
      Uri.parse(epSubmitAnswers.replaceFirst("{{roundId}}", roundId)),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      },
      body: json.encode({'answers': answers}),
    );
    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }else{
      return {"success": false, "error": "Failed to submit response"};
    }
  }

  Future<List<GameRound>> getRounds(String type) async {
    final response = await http.get(
      Uri.parse(epTriviaGetRounds.replaceFirst("{{type}}", type)),
      headers: {'Authorization': 'Bearer $authToken'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => GameRound.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load $type rounds');
    }
  }

  Future<GameRoundDetails> getRoundDetails(String roundId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/gameRound/$roundId/detail'),
      headers: {'Authorization': 'Bearer $authToken'},
    );

    if (response.statusCode == 200) {
      return GameRoundDetails.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load round details');
    }
  }

  Future<GameRound> getRoundWithDetails(String roundId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/game/rounds/$roundId/details'),
      headers: {'Authorization': 'Bearer $authToken'},
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final round = GameRound.fromJson(jsonData['round']);

      // Add parsed game data back to the round object
      return round.copyWith(
        gameSpecificData: jsonData['gameData'],
      );
    } else {
      throw Exception('Failed to load round details');
    }
  }

  getUserStats() {}

  getUserHistory() {}

  Future<List<String>> fetchJoinedRoundIds(String userGameProfileId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/personGame/$userGameProfileId/joinedRounds'),
      headers: {'Authorization': 'Bearer $authToken'},
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return List<String>.from(jsonData['roundIds']);
    } else {
      throw Exception('Failed to load joined rounds');
    }
  }
}