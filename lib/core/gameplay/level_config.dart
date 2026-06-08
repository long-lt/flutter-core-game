class LevelConfig {
  final String id;
  final String gameId;
  final int levelNumber;
  final int difficulty;
  final Map<String, dynamic> data;

  const LevelConfig({
    required this.id,
    required this.gameId,
    required this.levelNumber,
    required this.difficulty,
    required this.data,
  });

  factory LevelConfig.fromJson(Map<String, dynamic> json) {
    return LevelConfig(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      levelNumber: json['levelNumber'] as int,
      difficulty: json['difficulty'] as int,
      data: Map<String, dynamic>.from(json['data'] as Map),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gameId': gameId,
      'levelNumber': levelNumber,
      'difficulty': difficulty,
      'data': data,
    };
  }
}
