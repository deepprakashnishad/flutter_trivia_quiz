import 'package:flutter/foundation.dart';

import '../models/game_data.dart';
import '../models/game_round.dart';
import '../services/game_repository.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class GameController<T> extends StateNotifier<T> {
  GameController(T state) : super(state);

  Future<void> submit();
}

class TriviaController extends GameController<Map<String, dynamic>> {
  final GameRepository repository;
  final TriviaGameData triviaData;
  final GameRound round;

  TriviaController({
    required this.triviaData,
    required this.round,
    required this.repository,
  }) : super({});

  void recordResponse(String questionId, dynamic response) {
    state = {
      ...state,
      questionId: response,
    };
  }

  int get answeredCount => state.length;

  @override
  Future<Map<String, dynamic>> submit() async {
    return await repository.submitAnswers(round.id, state);
  }
}

