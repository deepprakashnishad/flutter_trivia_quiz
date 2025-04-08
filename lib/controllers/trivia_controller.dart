import 'package:flash_trivia_quiz/utils/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trivia_round.dart';
import '../services/trivia_repository.dart';
import '../utils/config.dart';

final triviaRepositoryProvider = Provider<TriviaRepository>((ref) {

  var token = authToken;

  return TriviaRepository(
    authToken: token
  );
});

final triviaControllerProvider =
StateNotifierProvider<TriviaController, AsyncValue<TriviaRound?>>((ref) {
  final repository = ref.watch(triviaRepositoryProvider);
  return TriviaController(repository);
});

class TriviaController extends StateNotifier<AsyncValue<TriviaRound?>> {
  final TriviaRepository _repository;

  TriviaController(this._repository) : super(const AsyncValue.loading()) {
    loadCurrentRound();
  }

  Future<void> loadCurrentRound() async {
    state = const AsyncValue.loading();
    try {
      final round = await _repository.getCurrentRound();
      state = AsyncValue.data(round);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> joinRound(double betAmount) async {
    try {
      final currentRound = state.value;
      if (currentRound != null) {
        await _repository.joinRound(currentRound.id, betAmount);
        await loadCurrentRound(); // Refresh the round data
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> submitAnswers(List<int> answers) async {
    try {
      final currentRound = state.value;
      if (currentRound != null) {
        await _repository.submitAnswers(currentRound.id, answers);
        await loadCurrentRound(); // Refresh the round data
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}