enum GameType {
  trivia,
  fastClick,
  typingChallenge,
  memoryGame,
  unknown
  // Add more types as needed
}

class GameRound {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final double potAmount;
  final String? winnerId;
  final String title;
  final GameType type;
  final String category;
  final double entryFee;
  final int? participantCount;
  final dynamic gameSpecificData; // Flexible field for game-specific data

  GameRound({
    required this.id,
    required this.type,
    required this.category,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.potAmount,
    required this.entryFee,
    this.participantCount=0,
    this.winnerId,
    this.gameSpecificData
  });

  factory GameRound.fromJson(Map<String, dynamic> json) {
    return GameRound(
      id: json['id']??json['_id'],
      title: json['title'],
      type: _parseGameType(json['type']),
      category: json['category']??'trivia',
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      entryFee: json['entryFee']?.toDouble() ?? 0.0,
      potAmount: json['potAmount'].toDouble(),
      participantCount: (json['participantCount'] as int?) ?? 0,
      winnerId: json['winnerId'],
      gameSpecificData: json['gameData'],
    );
  }

  static GameType _parseGameType(String type) {
    switch (type.toLowerCase()) {
      case 'trivia': return GameType.trivia;
      case 'fastclick': return GameType.fastClick;
      case 'typing': return GameType.typingChallenge;
      case 'memory': return GameType.memoryGame;
      default: return GameType.unknown;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gameSpecificData': gameSpecificData,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'potAmount': potAmount,
      'winnerId': winnerId,
      'entryFee': entryFee,
      'category': category,
      'participantCount': participantCount,
      'type': type,
      'title': title
    };
  }

  GameRound copyWith({
    Map<String, dynamic>? gameSpecificData,
    // Add other fields as needed
  }) {
    return GameRound(
      id: id,
      type: type,
      category: category,
      title: title,
      startTime: startTime,
      endTime: endTime,
      entryFee: entryFee,
      potAmount: potAmount,
      winnerId: winnerId,
      participantCount: participantCount,
      gameSpecificData: gameSpecificData ?? this.gameSpecificData,
    );
  }

  factory GameRound.unknown() {
    return GameRound(
      id: 'unknown',
      title: 'Unknown Game',
      category: "unknown",
      startTime: DateTime(2025),
      endTime: DateTime(2025),
      entryFee: 0.0,
      potAmount: 0.0,
      participantCount: 0,
      winnerId: "unknown",
      type: GameType.unknown, // Make sure this exists in your enum
    );
  }
}

class TriviaQuestion {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;

  TriviaQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  factory TriviaQuestion.fromJson(Map<String, dynamic> json) {
    return TriviaQuestion(
      id: json['id'],
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswer: json['correctAnswer'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
    };
  }
}