import 'package:flash_trivia_quiz/screens/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';

class TriviaQuiz extends StatelessWidget {
  const TriviaQuiz({super.key});

  @override
  Widget build(BuildContext context) {
    const Map<String, dynamic> resultData = {
      'score': 20,
      'timeTaken': 0,
      'correctAnswers': 2,
      'position': -1,
      'questions': [
        {
          "question": "What is the capital of France?",
          "options": [
            "London",
            "Paris",
            "Berlin",
            "Madrid"
          ],
          "id": "abc",
          "correctAnswer": "Paris"
        },
        {
          "question": "What is the capital of Britain?",
          "options": [
            "London",
            "Paris",
            "Berlin",
            "Madrid"
          ],
          "id": "pqr",
          "correctAnswer": "London"
        }
      ],
      'totalQuestions': 2
    };
    return ProviderScope(
      child: MaterialApp(
        title: 'Flash Trivia Bet',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          textTheme: GoogleFonts.poppinsTextTheme(
            Theme.of(context).textTheme,
          ),
        ),
        home: const HomeScreen(),
        // home: const ResultScreen(resultData: resultData)
      ),
    );
  }
}