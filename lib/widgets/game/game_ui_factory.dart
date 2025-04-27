import 'package:flash_trivia_quiz/utils/snackbar_helper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../models/game_data.dart';
import '../../models/game_round.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/game_providers.dart';
import '../../screens/result_screen.dart';

abstract class GameWidget extends ConsumerStatefulWidget {
  final GameRound round;
  final GameData? gameData; // allow nullable

  const GameWidget({
    super.key,
    required this.round,
    this.gameData,
  });

  @override
  ConsumerState<GameWidget> createState();
}

class GameUIFactory {
  static GameWidget createWidget({
    required GameRound round,
    required GameData gameData,
  }) {
    switch (round.type) {
      case GameType.trivia:
        return TriviaGameWidget(
          round: round,
          triviaData: gameData as TriviaGameData,
        );
      case GameType.fastClick:
        return FastClickGameWidget(
          round: round,
          gameData: gameData as FastClickGameData,
        );
      case GameType.typingChallenge:
        return TypingGameWidget(
          round: round,
          gameData: gameData as TypingGameData,
        );
      default:
        return UnknownGameWidget(round: GameRound.unknown());
    }
  }
}

class TriviaGameWidget extends GameWidget {
  final TriviaGameData triviaData;

  const TriviaGameWidget({
    super.key,
    required super.round,
    required this.triviaData,
  }) : super();

  @override
  ConsumerState<TriviaGameWidget> createState() => _TriviaGameWidgetState();
}

class _TriviaGameWidgetState extends ConsumerState<TriviaGameWidget> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(
      triviaControllerProvider((triviaData: widget.triviaData, round: widget.round)).notifier,
    );
    final answers = ref.watch(
      triviaControllerProvider((triviaData: widget.triviaData, round: widget.round)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.round.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.triviaData.questions.length} questions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.triviaData.questions.length,
              itemBuilder: (ctx, index) {
                final question = widget.triviaData.questions[index];
                final selectedAnswer = answers[question.id];

                return QuestionCard(
                  question: question,
                  questionNumber: index + 1,
                  selectedAnswer: selectedAnswer,
                  onAnswerSelected: (option) {
                    controller.recordResponse(question.id, option);
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : () async {
                  final shouldSubmit = await _confirmSubmit(context);

                  if (shouldSubmit != true) return; // user cancelled

                  setState(() {
                    _isSubmitting = true;
                  });

                  try {
                    Map<String, dynamic> response = await controller.submit();
                    if (response['success']) {
                      showAwesomeSnackBar(
                        context,
                        "Response submitted successfully",
                        title: "Success",
                        contentType: MessageType.success,
                      );
                      Map<String, dynamic> data = response['resultData'];
                      List<Map<String, dynamic>> resQuestions = [];
                      for(int i=0; i < widget.triviaData.questions.length; i++){
                        TriviaQuestion ques =  widget.triviaData.questions[i];
                        Map<String, dynamic> question = ques.toJson();
                        if(data['responseData'][question['id']] != null){
                          question['isCorrect'] = data['responseData'][question['id']]['isCorrect'];
                          question['selectedOption'] = data['responseData'][question['id']]['selectedOption'];
                        }
                        resQuestions.add(question);
                      }
                      data['questions'] = resQuestions;
                      data['totalQuestions'] = widget.triviaData.questions.length;
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ResultScreen(resultData: data),
                        ),
                      );
                    } else {
                      showAwesomeSnackBar(
                        context,
                        response['error'],
                        title: "Error",
                        contentType: MessageType.failure,
                      );
                    }
                  } catch (e) {
                    showAwesomeSnackBar(
                      context,
                      "Something went wrong. Please try again.",
                      title: "Error",
                      contentType: MessageType.failure,
                    );
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isSubmitting = false;
                      });
                    }
                  }
                },
                child: _isSubmitting
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Submit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class FastClickGameWidget extends GameWidget {

  const FastClickGameWidget({required super.round, required super.gameData});

  @override
  ConsumerState<GameWidget> createState() {
    // TODO: implement createState
    throw UnimplementedError();
  }
}

class TypingGameWidget extends GameWidget {
  const TypingGameWidget({required super.round, required super.gameData});

  @override
  ConsumerState<GameWidget> createState() {
    // TODO: implement createState
    throw UnimplementedError();
  }
}

class QuestionCard extends StatelessWidget {
  final TriviaQuestion question;
  final int questionNumber;
  final String? selectedAnswer;
  final ValueChanged<String> onAnswerSelected;

  const QuestionCard({
    super.key,
    required this.question,
    required this.questionNumber,
    required this.selectedAnswer,
    required this.onAnswerSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Question $questionNumber',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              question.question,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...question.options.map((option) {
              final isSelected = selectedAnswer == option;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: OutlinedButton(
                  onPressed: () => onAnswerSelected(option),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).dividerColor,
                      width: 2,
                    ),
                    backgroundColor: isSelected
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                        : null,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      option,
                      style: TextStyle(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : null,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}



class UnknownGameWidget extends GameWidget {
  const UnknownGameWidget({super.key, required super.round})
      : super(gameData: null);

  @override
  ConsumerState<GameWidget> createState() {
    // TODO: implement createState
    throw UnimplementedError();
  }
}

Future<bool> _confirmSubmit(BuildContext context) async {
  return (await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirm Submission'),
      content: const Text('Are you sure you want to submit your answers?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Submit')),
      ],
    ),
  )) ?? false;
}