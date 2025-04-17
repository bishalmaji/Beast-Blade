// models/user_leaderboard.dart
class UserHighScore {
  final String username;
  final int highestScore;
  final String userImage;

  UserHighScore({
    required this.username,
    required this.highestScore,
    required this.userImage,
  });

  factory UserHighScore.fromJson(Map<String, dynamic> json) {
    return UserHighScore(
      username: json['username'],
      highestScore: json['highestScore'],
      userImage: json['userImage'] ?? '',
    );
  }
}

class UserAnimalPoints {
  final String username;
  final Map<String, int> animalPoints;
  final int totalAnimalPoints;
  final String mostKilledAnimal;
  final int mostKilledAnimalCount;
  final String userImage;

  UserAnimalPoints({
    required this.username,
    required this.animalPoints,
    required this.totalAnimalPoints,
    required this.mostKilledAnimal,
    required this.mostKilledAnimalCount,
    required this.userImage,
  });

  factory UserAnimalPoints.fromJson(Map<String, dynamic> json) {
    Map<String, int> animalPoints = {};
    json['animalPoints']?.forEach((key, value) {
      animalPoints[key] = value;
    });

    return UserAnimalPoints(
      username: json['username'],
      animalPoints: animalPoints,
      totalAnimalPoints: json['totalAnimalPoints'] ?? 0,
      mostKilledAnimal: json['mostKilledAnimal'] ?? 'horse',
      mostKilledAnimalCount: json['mostKilledAnimalCount'] ?? 0,
      userImage: json['userImage'] ?? '',
    );
  }
}