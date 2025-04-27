import 'package:flash_trivia_quiz/providers/round_providers.dart';
import 'package:flash_trivia_quiz/screens/profile_screen.dart';
import 'package:flash_trivia_quiz/screens/round_detail_screen.dart';
import 'package:flash_trivia_quiz/screens/wallet_screen.dart';
import 'package:flash_trivia_quiz/widgets/join_round_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../controllers/round_controller.dart';
import '../models/game_round.dart';
import '../providers/game_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final triviaState = ref.watch(gameRoundControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Flash Quiz',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.wallet),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const WalletScreen())
              ),
            ),
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen())
              ),
            )
          ],
      ),
      body: const SingleChildScrollView(
        child: Column(
          children: [
            _ActiveRoundsSection(),
            SizedBox(height: 24),
            _UpcomingRoundsSection(),
          ],
        ),
      ),
    );
  }
}

class _TriviaRoundView extends ConsumerWidget {
  final GameRound round;

  const _TriviaRoundView({required this.round});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool hasJoined = ref.watch(hasJoinedProvider(round.id));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPotInfo(context),
          const SizedBox(height: 20),
          if (!hasJoined) _buildJoinButton(context, ref),
          // if (isParticipant) _buildQuestionsList(ref),
        ],
      ),
    );
  }

  Widget _buildPotInfo(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Current Pot', style: GoogleFonts.poppins(fontSize: 18)),
            const SizedBox(height: 8),
            Text('\$${round.potAmount.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                    fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
                '${round.participantCount} participant${round.participantCount != 1 ? 's' : ''}',
                style: GoogleFonts.poppins()),
          ],
        ),
      ),
    );
  }

  Widget _buildJoinButton(BuildContext context, WidgetRef ref) {
    return GFButton(
      onPressed: () async {
        // Show a dialog to enter bet amount
        final betAmount = await showDialog<double>(
          context: context,
          builder: (context) => _BetAmountDialog(),
        );

        if (betAmount != null) {
          await ref.read(gameRoundControllerProvider.notifier).joinRound(context, betAmount);
        }
      },
      text: 'Join',
      size: GFSize.LARGE,
      fullWidthButton: true,
    );
  }

  /*Widget _buildQuestionsList(WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Questions', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...round.questions.map((question) => _QuestionCard(question: question)),
        const SizedBox(height: 20),
        GFButton(
          onPressed: () {
            // Submit answers logic
            // You'll need to track user answers first
          },
          text: 'Submit Answers',
          size: GFSize.LARGE,
          fullWidthButton: true,
        ),
      ],
    );
  }*/
}

class _ActiveRoundsSection extends ConsumerWidget {
  const _ActiveRoundsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeRounds = ref.watch(activeRoundsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Active Rounds',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        activeRounds.when(
          data: (rounds) {
            if (rounds.isEmpty) {
              return const EmptyState(message: 'No active rounds currently');
            }

            return Column(
              children: rounds
                  .map((round) => _RoundCard(round, isActive: true))
                  .toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('Error: $e')),
        ),
      ],
    );
  }
}

class _UpcomingRoundsSection extends ConsumerWidget {
  const _UpcomingRoundsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcomingRounds = ref.watch(upcomingRoundsProvider); // Implement this provider

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Upcoming Rounds',
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        upcomingRounds.when(
            data: (rounds){
              if (rounds.isEmpty) {
                return const EmptyState(message: 'No upcoming rounds currently');
              }

              return Column(
                children: rounds
                    .map((round) => _RoundCard(round, isActive: true))
                    .toList(),
              );
            },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('Error: $e')),
        )
      ],
    );
  }
}

class _RoundCard extends ConsumerWidget {
  final GameRound round;
  final bool isActive;

  const _RoundCard(this.round, {required this.isActive});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final hasJoined = ref.watch(hasJoinedProvider(round.id));

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(round.title,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
                Chip(
                  label: Text(round.category),
                  backgroundColor: Colors.blue[50],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${DateFormat('MMM dd, yyyy').format(round.startTime)} • '
                  '${DateFormat.jm().format(round.startTime)} - ${DateFormat.jm().format(round.endTime)}',
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            if (isActive) ...[
              _buildProgressIndicator(context),
              const SizedBox(height: 8),
              JoinRoundButton(
                roundId: round.id,
                entryFee: round.entryFee,
                isAlreadyJoined: hasJoined,
                title: hasJoined? "Enter": "Join",
                onCompleted: (result)=>postJoinRoundProcessing(context, result, round),
              )
              /*GFButton(
                onPressed: () => _joinRound(context, round),
                text: 'Join Round',
                fullWidthButton: true,
              ),*/
            ] else ...[
              GFButton(
                onPressed: () => _registerForRound(context, round),
                text: 'Register',
                type: GFButtonType.outline,
                fullWidthButton: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  postJoinRoundProcessing(BuildContext context,dynamic result, GameRound round){
    final now = DateTime.now();
    if (round.startTime.isBefore(now)) {
      // Round is active → navigate
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoundDetailScreen(roundId: round.id),
        ),
      );
    } else {
      // Round is scheduled for future → maybe show a message or nothing
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Round joined. Starts at ${round.startTime}"),
      ));
    }
  }

  Widget _buildProgressIndicator(BuildContext context) {
    final progress = _calculateProgress(round);
    return Column(
      children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[200],
          color: Colors.blue,
        ),
        const SizedBox(height: 4),
        Text(
          '${(progress * 100).toStringAsFixed(0)}% completed',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
      ],
    );
  }

  double _calculateProgress(GameRound round) {
    final now = DateTime.now();
    final totalDuration = round.endTime.difference(round.startTime).inSeconds;
    final elapsed = now.difference(round.startTime).inSeconds;
    return (elapsed / totalDuration).clamp(0.0, 1.0);
  }

  void _registerForRound(BuildContext context, GameRound round) {
    // Implement registration logic
  }
}

class EmptyState extends StatelessWidget {
  final String message;

  const EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(message, style: GoogleFonts.poppins(color: Colors.grey)),
      ),
    );
  }
}

class _BetAmountDialog extends StatefulWidget {
  @override
  State<_BetAmountDialog> createState() => _BetAmountDialogState();
}

class _BetAmountDialogState extends State<_BetAmountDialog> {
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Enter Bet Amount', style: GoogleFonts.poppins()),
      content: TextField(
        controller: _amountController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          prefixText: '\$',
          hintText: '0.00',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        GFButton(
          onPressed: () {
            final amount = double.tryParse(_amountController.text);
            if (amount != null && amount > 0) {
              Navigator.pop(context, amount);
            }
          },
          text: 'Confirm',
        ),
      ],
    );
  }
}

class _QuestionCard extends StatefulWidget {
  final TriviaQuestion question;

  const _QuestionCard({required this.question});

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  int? selectedAnswerIndex;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.question.question,
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...widget.question.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              return RadioListTile<int>(
                title: Text(option, style: GoogleFonts.poppins()),
                value: index,
                groupValue: selectedAnswerIndex,
                onChanged: (value) {
                  setState(() {
                    selectedAnswerIndex = value;
                  });
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}