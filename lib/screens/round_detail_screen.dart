import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/round_providers.dart';
import '../widgets/game/game_ui_factory.dart';

class RoundDetailScreen extends ConsumerWidget {
  final String roundId;

  const RoundDetailScreen({super.key, required this.roundId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roundAsync = ref.watch(roundDetailsProvider(roundId));

    return Scaffold(
      appBar: AppBar(title: const Text('Round Details')),
      body: roundAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (round) {
          final gameData = round.gameData;
          return GameUIFactory.createWidget(
            round: round.round,
            gameData: gameData,
          );
        },
      ),
    );
  }
}