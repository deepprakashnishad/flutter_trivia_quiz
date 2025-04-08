class TriviaRound {
  final String id;
  final List<TriviaQuestion> questions;
  final DateTime startTime;
  final DateTime endTime;
  final double potAmount;
  final List<String> participantIds;
  final String? winnerId;

  TriviaRound({
    required this.id,
    required this.questions,
    required this.startTime,
    required this.endTime,
    required this.potAmount,
    required this.participantIds,
    this.winnerId,
  });

  factory TriviaRound.fromJson(Map<String, dynamic> json) {
    return TriviaRound(
      id: json['id'],
      questions: (json['questions'] as List)
          .map((q) => TriviaQuestion.fromJson(q))
          .toList(),
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      potAmount: json['potAmount'].toDouble(),
      participantIds: List<String>.from(json['participants']),
      winnerId: json['winnerId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'questions': questions.map((q) => q.toJson()).toList(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'potAmount': potAmount,
      'participantIds': participantIds,
      'winnerId': winnerId,
    };
  }
}

class TriviaQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;

  TriviaQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  factory TriviaQuestion.fromJson(Map<String, dynamic> json) {
    return TriviaQuestion(
      id: json['id'],
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctAnswerIndex': correctAnswerIndex,
    };
  }
}