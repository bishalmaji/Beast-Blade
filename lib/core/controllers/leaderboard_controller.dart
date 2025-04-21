import 'package:clash_duo/core/constants.dart';
import 'package:clash_duo/utils/high_score_manager.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:convert';

import '../models/user_model.dart';



class LeaderboardController extends GetxController {
  final IO.Socket socket;
  var highScores = <UserHighScore>[].obs;
  var animalLeaderboard = <UserAnimalPoints>[].obs;
  var isLoading = true.obs;
  String currentUsername = ''; // Add this line
  var currentHS = 0.obs;

// In LeaderboardController
  final Rx<User> currentUser = User(
    username: '',
    email: '',
    highestScore: 0,
    animalPoints: const {},
  ).obs;
  LeaderboardController() : socket = IO.io('https://brute-ninja-api.onrender.com', <String, dynamic>{
    'transports': ['websocket'],
    'autoConnect': false,
  }) {
    socket.connect();
    _setupSocketListeners();
    fetchLeaderboards();
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }
  void _setupSocketListeners() {
    socket.on('connect', (_) {
      print('Socket connected');
    });

    // socket.on('highScoreUpdate', (data) {
    //   highScores.value = List<Map<String, dynamic>>.from(data)
    //       .map((item) => UserHighScore.fromJson(item))
    //       .toList();
    // });

    // socket.on('animalPointsUpdate', (data) {
    //   animalLeaderboard.value = List<Map<String, dynamic>>.from(data)
    //       .map((item) => UserAnimalPoints.fromJson(item))
    //       .toList();
    // });

    socket.on('animalPointsUpdate', (data) async {
      final rawList = List<Map<String, dynamic>>.from(data)
          .map((item) => UserAnimalPoints.fromJson(item))
          .toList();
      final orderedList = _reorderLeaderboard(rawList,true); // Reorder here
      animalLeaderboard.value = await orderedList;
    });

    socket.on('disconnect', (_) {
      print('Socket disconnected');
    });
  }

  Future<void> fetchLeaderboards() async {
    try {
      isLoading(true);
      await Future.wait([
        fetchAnimalLeaderboard(),
      ]);
    } finally {
      isLoading(false);
    }
  }

  // Future<void> fetchHighScores() async {
  //   try {
  //     final response = await http.get(
  //       Uri.parse('https://brute-ninja-api.onrender.com/api/leaderboard/high-score'),
  //
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final List<dynamic> data = json.decode(response.body);
  //       highScores.value = data.map((item) => UserHighScore.fromJson(item)).toList();
  //     }
  //   } catch (e) {
  //     print('Error fetching high scores: $e');
  //   }
  // }

  // Future<void> fetchAnimalLeaderboard() async {
  //   try {
  //     final response = await http.get(
  //       Uri.parse('https://brute-ninja-api.onrender.com/api/leaderboard/animal-points'),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final List<dynamic> data = json.decode(response.body);
  //       animalLeaderboard.value = data.map((item) => UserAnimalPoints.fromJson(item)).toList();
  //     }
  //   } catch (e) {
  //     print('Error fetching animal leaderboard: $e');
  //   }
  // }
  Future<void> fetchAnimalLeaderboard() async {
    try {
      final response = await http.get(
        Uri.parse('https://brute-ninja-api.onrender.com/api/leaderboard/animal-points'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final rawList = data.map((item) => UserAnimalPoints.fromJson(item)).toList();

        final orderedList = _reorderLeaderboard(rawList,false); // Reorder here

        animalLeaderboard.value = await orderedList;
        // print("after reorder--$orderedList");
        //
        // print("after reorder${animalLeaderboard.value.first.username }");

      }
    } catch (e) {
      // print('Error fetching animal leaderboard: $e');
    }
  }

  Future<List<UserAnimalPoints>> _reorderLeaderboard(List<UserAnimalPoints> list, bool fromSocket) async {
    final prefs = await SharedPreferences.getInstance();
    final uname= prefs.getString(AppConstants.username);

    final userIndex = list.indexWhere((user) => user.username == uname);
    if (userIndex == -1){
      // print("no user fount match$uname");
      return list;
    }
    final currentUser = list.removeAt(userIndex);
    return [currentUser, ...list];
    // if(fromSocket){
    //   final prefs = await SharedPreferences.getInstance();
    //   final uname= prefs.getString(AppConstants.username);
    //   final userIndex = list.indexWhere((user) => user.username == uname);
    //   if (userIndex == -1) return list;
    //   final currentUser = list.removeAt(userIndex);
    //   return [currentUser, ...list];
    // }else{
    //   final userIndex = list.indexWhere((user) => user.username == currentUsername);
    //   if (userIndex == -1) return list;
    //   final currentUser = list.removeAt(userIndex);
    //   return [currentUser, ...list];
    // }

  }

  Future<void> updateHighScore( int score) async {
    try {
      String token=await getToken();
      String username=await getUname();

      final response = await http.post(
        Uri.parse('https://brute-ninja-api.onrender.com/api/leaderboard/high-score'),
        headers: {'Content-Type': 'application/json','x-auth-token':token},

        body: jsonEncode({'username': username, 'score': score}),
      );

      if (response.statusCode == 200) {
        // print('High score updated successfully');
      } else {
        // print('Failed to update high score: ${response.statusCode}');
      }
    } catch (e) {
      // print('Error updating high score: $e');
    }
  }

  Future<void> updateAnimalPoints(Map<String, int> animalCounts) async {
    String token = await getToken();
    String uName = await getUname();

    // Remove ".png" from each key
    Map<String, int> cleanedAnimalCounts = {
      for (var entry in animalCounts.entries)
        entry.key.replaceAll('.png', ''): entry.value
    };

    try {
      final response = await http.post(
        Uri.parse('https://brute-ninja-api.onrender.com/api/leaderboard/animal-points'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token,
        },
        body: jsonEncode({
          'username': uName,
          'animalCounts': cleanedAnimalCounts,
        }),
      );

      if (response.statusCode == 200) {
        // print('Animal points updated successfully');
        // await fetchAnimalLeaderboard();
      } else {
        // print('Failed to update animal points: ${response.statusCode}');
      }
    } catch (e) {
      // print('Error updating animal points: $e');
    }
  }

  Future<String> getUname() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.username)??"";
  }
  Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.authToken)??"";
  }
  Future<void> fetchUserData() async {
    try {
      String token = await getToken();
      final response = await http.get(
        Uri.parse('https://brute-ninja-api.onrender.com/api/auth/me'),
        headers: {'Content-Type': 'application/json', 'x-auth-token': token},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        currentUser.value = User.fromJson(data); // Store user data
        currentUsername = currentUser.value.username; // Update username
         currentHS.value=currentUser.value.highestScore;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.username,  currentUser.value.username);

        // print("User data fetched--------: ${currentUser.value}");
      } else {
        // print('Failed to fetch user data:');
      }
    } catch (e) {
      // print('Error fetching user data');
    }
  }

  @override
  void onClose() {
    socket.disconnect();
    super.onClose();
  }
}