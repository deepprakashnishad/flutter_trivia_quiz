import 'dart:convert';
import 'package:flash_trivia_quiz/utils/config.dart';
import 'package:http/http.dart' as http;
import '../models/trivia_round.dart';
import '../utils/config.dart';

class TriviaRepository {
  final String authToken;

  TriviaRepository({required this.authToken});

  Future<TriviaRound> getCurrentRound() async {
    final response = await http.get(
      Uri.parse(epTriviaGetCurrentRound),
      headers: {'Authorization': 'Bearer $authToken'},
    );

    if (response.statusCode == 200) {
      final parsedRes = json.decode(response.body);

      return TriviaRound.fromJson(parsedRes);
    } else {
      throw Exception('Failed to load current round');
    }
  }

  Future<void> joinRound(String roundId, double betAmount) async {
    final response = await http.post(
      Uri.parse(epTriviaJoinRound),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      },
      body: json.encode({'betAmount': betAmount}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to join round');
    }
  }

  Future<void> submitAnswers(String roundId, List<int> answers) async {
    final response = await http.post(
      Uri.parse(epSubmitAnswers.replaceFirst("{{roundId}}", roundId)),
      headers: {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      },
      body: json.encode({'answers': answers}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to submit answers');
    }
  }
}