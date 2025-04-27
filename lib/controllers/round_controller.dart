import 'package:flash_trivia_quiz/utils/config.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/game_round.dart';
import '../providers/auth_provider.dart';
import '../services/game_repository.dart';
import '../utils/config.dart';
import '../utils/snackbar_helper.dart';

final gameRepositoryProvider = Provider<GameRepository>((ref) {

  final String? authToken = ref.watch(authTokenProvider);

  return GameRepository(
    authToken: authToken
  );
});

final gameRoundControllerProvider =
StateNotifierProvider<GameRoundController, AsyncValue<GameRound?>>((ref) {
  final repository = ref.watch(gameRepositoryProvider);
  return GameRoundController(repository);
});

class GameRoundController extends StateNotifier<AsyncValue<GameRound?>> {
  final GameRepository _repository;

  GameRoundController(this._repository) : super(const AsyncValue.loading()) {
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

  Future<void> joinRound(BuildContext context, double betAmount) async {
    try {
      final currentRound = state.value;
      if (currentRound != null) {
        await _repository.joinRound(currentRound.id, betAmount);
        await loadCurrentRound(); // Refresh the round data
        showAwesomeSnackBar(
          context, "Registered for current round",
          title: 'Joining Successful',
          contentType: MessageType.success,
        );
      }
    } catch (e, st) {
      showAwesomeSnackBar(
        context, e.toString(),
        title: 'Error',
        contentType: MessageType.failure,
      );
      state = AsyncValue.error(e, st);
    }
  }
}