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
  final String id;
  final String username;
  final int highestScore;
  final Map<String, int> animalPoints;
  final String userImage;
  final DateTime createdAt;
  final int totalAnimalPoints;
  final String mostKilledAnimal;
  final int mostKilledAnimalCount;

  UserAnimalPoints({
    required this.id,
    required this.username,
    required this.highestScore,
    required this.animalPoints,
    required this.userImage,
    required this.createdAt,
    required this.totalAnimalPoints,
    required this.mostKilledAnimal,
    required this.mostKilledAnimalCount,
  });

  factory UserAnimalPoints.fromJson(Map<String, dynamic> json) {
    Map<String, int> animalPoints = {};
    if (json['animalPoints'] != null) {
      json['animalPoints'].forEach((key, value) {
        animalPoints[key] = value;
      });
    }

    return UserAnimalPoints(
      id: json['_id'] ?? '',
      username: json['username'] ?? '',
      highestScore: json['highestScore'] ?? 0,
      animalPoints: animalPoints,
      userImage: json['userImage'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      totalAnimalPoints: json['totalAnimalPoints'] ?? 0,
      mostKilledAnimal: json['mostKilledAnimal'] ?? 'horse',
      mostKilledAnimalCount: json['mostKilledAnimalCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
      'highestScore': highestScore,
      'animalPoints': animalPoints,
      'userImage': userImage,
      'createdAt': createdAt.toIso8601String(),
      'totalAnimalPoints': totalAnimalPoints,
      'mostKilledAnimal': mostKilledAnimal,
      'mostKilledAnimalCount': mostKilledAnimalCount,
    };
  }
}
class User {
  final String? id;
  final String username;
  final String email;
  final int highestScore;
  final Map<String, int> animalPoints;
  final String? userImage;

  User({
    this.id,
    required this.username,
    required this.email,
    this.highestScore = 0,
    this.animalPoints = const {
      'horse': 0,
      'pig': 0,
      'sheep': 0,
      'chicken': 0,
      'insect': 0,
    },
    this.userImage,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'],
      username: json['username'],
      email: json['email'],
      highestScore: json['highestScore'] ?? 0,
      animalPoints: {
        'horse': json['animalPoints']?['horse'] ?? 0,
        'pig': json['animalPoints']?['pig'] ?? 0,
        'sheep': json['animalPoints']?['sheep'] ?? 0,
        'chicken': json['animalPoints']?['chicken'] ?? 0,
        'insect': json['animalPoints']?['insect'] ?? 0,
      },
      userImage: json['userImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
      'email': email,
      'highestScore': highestScore,
      'animalPoints': animalPoints,
      'userImage': userImage,
    };
  }
}