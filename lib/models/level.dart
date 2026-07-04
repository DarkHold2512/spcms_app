class Level {
  final int levelId;
  final String levelName;

  Level({
    required this.levelId,
    required this.levelName,
  });

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      levelId: json['LevelID'],
      levelName: json['LevelName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'LevelID': levelId,
      'LevelName': levelName,
    };
  }
}