import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/game_controller.dart';
import '../controllers/round_controller.dart';
import '../models/game_data.dart';
import '../models/history_entry.dart';
import '../models/game_round.dart';
import '../models/user_stats.dart';

final triviaControllerProvider = StateNotifierProvider.autoDispose
    .family<TriviaController, Map<String, dynamic>, ({TriviaGameData triviaData, GameRound round})>(
      (ref, args) {
    final repository = ref.watch(gameRepositoryProvider); // assuming you have this
    return TriviaController(
      triviaData: args.triviaData,
      round: args.round,
      repository: repository,
    );
  },
);

final activeRoundsProvider = FutureProvider<List<GameRound>>((ref) async {
  final repository = ref.watch(gameRepositoryProvider);
  return repository.getRounds("active");
});

final upcomingRoundsProvider = FutureProvider<List<GameRound>>((ref) async {
  final repository = ref.watch(gameRepositoryProvider);
  return repository.getRounds("upcoming");
});

final userStatsProvider = FutureProvider<UserStats>((ref) async {
  final repository = ref.watch(gameRepositoryProvider);
  return repository.getUserStats();
});

final userHistoryProvider = FutureProvider<List<HistoryEntry>>((ref) async {
  final repository = ref.watch(gameRepositoryProvider);
  return repository.getUserHistory();
});

