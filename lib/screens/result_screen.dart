import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';

class ResultScreen extends StatefulWidget {
  final Map<String, dynamic> resultData;

  const ResultScreen({Key? key, required this.resultData}) : super(key: key);

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late ConfettiController _confettiController;

  bool get isResultAwaited => (widget.resultData['position'] ?? -1) == -1;
  bool get isWinner => (widget.resultData['position'] ?? -1) == 1;
  bool get isParticipant => (widget.resultData['position'] ?? -1) > 1;

  int get totalQuestions => widget.resultData['totalQuestions'] ?? 0;
  int get correctAnswers => widget.resultData['correctAnswers'] ?? 0;
  int get wrongAnswers => totalQuestions - correctAnswers;
  int get score => widget.resultData['score'] ?? 0;
  int get position => widget.resultData['position'] ?? -1;

  List<dynamic> get questions => widget.resultData['questions'] ?? [];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    if (isWinner) {
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Game Result'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Text(
                  isResultAwaited
                      ? "⏳ Result Awaited"
                      : isWinner
                      ? "🎉 You Won! 🎉"
                      : "👏 Good Job!",
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: isResultAwaited ? Colors.grey : (isWinner ? Colors.green : Colors.orange),
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                if (!isResultAwaited)
                  Text(
                    "🏆 You finished ${ordinal(position)}",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                const SizedBox(height: 20),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    child: Column(
                      children: [
                        Text("📚 Total Questions: $totalQuestions"),
                        Text("✅ Correct Answers: $correctAnswers"),
                        Text("❌ Wrong Answers: $wrongAnswers"),
                        Text("🎯 Score: $score"),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView.builder(
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      final question = questions[index];
                      final isCorrect = question['isCorrect'] as bool? ?? false;
                      return Card(
                        color: isCorrect ? Colors.green.shade50 : Colors.red.shade50,
                        child: ListTile(
                          title: Text(question['questionText'] ?? 'Question'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Your Answer: ${question['selectedOption'] ?? '-'}"),
                              Text("Correct Answer: ${question['correctAnswer'] ?? '-'}"),
                            ],
                          ),
                          trailing: Icon(
                            isCorrect ? Icons.check_circle : Icons.cancel,
                            color: isCorrect ? Colors.green : Colors.red,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isWinner)
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              maxBlastForce: 30,
              minBlastForce: 10,
              gravity: 0.3,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
              ],
            ),
          ),
      ],
    );
  }

  String ordinal(int number) {
    if (number >= 11 && number <= 13) {
      return "${number}th";
    }
    switch (number % 10) {
      case 1:
        return "${number}st";
      case 2:
        return "${number}nd";
      case 3:
        return "${number}rd";
      default:
        return "${number}th";
    }
  }
}
