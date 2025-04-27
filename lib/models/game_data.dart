import 'game_round.dart';

abstract class GameData {
  final GameType type;
  final Map<String, dynamic>? settings;

  GameData({required this.type, this.settings});

  Map<String, dynamic> toJson();
}

class TriviaGameData extends GameData {
  final List<TriviaQuestion> questions;
  final int? timeLimit;

  TriviaGameData({
    required this.questions,
    this.timeLimit,
    Map<String, dynamic>? settings,
  }) : super(type: GameType.trivia, settings: settings);

  factory TriviaGameData.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return TriviaGameData(
      questions: (data['questions'] as List)
          .map((q) => TriviaQuestion.fromJson(q))
          .toList(),
      settings: json['settings'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type.toString(),
      'questions': questions.map((q) => q.toJson()).toList(),
      'settings': settings,
    };
  }
}

class FastClickGameData extends GameData {
  final int targetCount;
  final int timeLimit;
  final String difficulty;

  FastClickGameData({
    required this.targetCount,
    required this.timeLimit,
    this.difficulty = 'medium',
    Map<String, dynamic>? settings,
  }) : super(type: GameType.fastClick, settings: settings);

  factory FastClickGameData.fromJson(Map<String, dynamic> json) {
    return FastClickGameData(
      targetCount: json['targetCount'],
      timeLimit: json['timeLimit'],
      difficulty: json['difficulty'] ?? 'medium',
      settings: json['settings'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type.toString(),
      'targetCount': targetCount,
      'timeLimit': timeLimit,
      'difficulty': difficulty,
      'settings': settings,
    };
  }
}

class TypingGameData extends GameData {
  final String textToType;
  final int timeLimit;
  final bool allowBackspace;

  TypingGameData({
    required this.textToType,
    required this.timeLimit,
    this.allowBackspace = true,
    Map<String, dynamic>? settings,
  }) : super(type: GameType.typingChallenge, settings: settings);

  factory TypingGameData.fromJson(Map<String, dynamic> json) {
    return TypingGameData(
      textToType: json['textToType'],
      timeLimit: json['timeLimit'],
      allowBackspace: json['allowBackspace'] ?? true,
      settings: json['settings'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': type.toString(),
      'textToType': textToType,
      'timeLimit': timeLimit,
      'allowBackspace': allowBackspace,
      'settings': settings,
    };
  }
}