import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getwidget/getwidget.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/trivia_controller.dart';
import '../models/trivia_round.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final triviaState = ref.watch(triviaControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Flash Trivia Bet',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: triviaState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (round) {
          if (round == null) {
            return const Center(child: Text('No active trivia round'));
          }
          return _TriviaRoundView(round: round);
        },
      ),
    );
  }
}

class _TriviaRoundView extends ConsumerWidget {
  final TriviaRound round;

  const _TriviaRoundView({required this.round});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isParticipant = round.participantIds.contains('current-user-id'); // Replace with actual user ID

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPotInfo(context),
          const SizedBox(height: 20),
          if (!isParticipant) _buildJoinButton(context, ref),
          if (isParticipant) _buildQuestionsList(ref),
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
                '${round.participantIds.length} participant${round.participantIds.length != 1 ? 's' : ''}',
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
          await ref.read(triviaControllerProvider.notifier).joinRound(betAmount);
        }
      },
      text: 'Join Round',
      size: GFSize.LARGE,
      fullWidthButton: true,
    );
  }

  Widget _buildQuestionsList(WidgetRef ref) {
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