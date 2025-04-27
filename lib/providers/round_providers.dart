import 'package:flash_trivia_quiz/providers/person_game_provider.dart';
import 'package:flash_trivia_quiz/services/game_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/round_controller.dart';
import '../models/game_round_details.dart';

final roundDetailsProvider = FutureProvider.family<GameRoundDetails, String>((ref, roundId) async {
  final repository = ref.watch(gameRepositoryProvider);
  return repository.getRoundDetails(roundId);
});

final joinRoundProvider = FutureProvider.family<Map<String, dynamic>, Map<String, dynamic>>((ref, data) async {
  if(data['roundId']=="" || data['roundId']==null){
    return {};
  }
  final repository = ref.watch(gameRepositoryProvider);
  return repository.joinRound(data['roundId'], data['betAmount']);
});

final joiningRoundIdProvider = StateProvider<String?>((ref) => null);

final joinedRoundsProvider = FutureProvider<List<String>>((ref) async {
  final GameRepository repo = ref.watch(gameRepositoryProvider);
  final String userGameProfileId = await ref.watch(userGameProfileIdProvider.future);
  List<String> roundIds = await repo.fetchJoinedRoundIds(userGameProfileId);
  return roundIds;
});

final hasJoinedProvider = Provider.family<bool, String>((ref, roundId) {
  final joinedRounds = ref.watch(joinedRoundsProvider).maybeWhen(
    data: (list) => list,
    orElse: () => [],
  );
  return joinedRounds.contains(roundId);
});
