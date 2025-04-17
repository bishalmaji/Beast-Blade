import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:convert';

import '../models/user_model.dart';



class LeaderboardController extends GetxController {
  final IO.Socket socket;
  var highScores = <UserHighScore>[].obs;
  var animalLeaderboard = <UserAnimalPoints>[].obs;
  var isLoading = true.obs;

  LeaderboardController() : socket = IO.io('https://brute-ninja-api.onrender.com', <String, dynamic>{
    'transports': ['websocket'],
    'autoConnect': false,
  }) {
    socket.connect();
    _setupSocketListeners();
    fetchLeaderboards();
  }

  void _setupSocketListeners() {
    socket.on('connect', (_) {
      print('Socket connected');
    });

    socket.on('highScoreUpdate', (data) {
      highScores.value = List<Map<String, dynamic>>.from(data)
          .map((item) => UserHighScore.fromJson(item))
          .toList();
    });

    socket.on('animalPointsUpdate', (data) {
      animalLeaderboard.value = List<Map<String, dynamic>>.from(data)
          .map((item) => UserAnimalPoints.fromJson(item))
          .toList();
    });

    socket.on('disconnect', (_) {
      print('Socket disconnected');
    });
  }

  Future<void> fetchLeaderboards() async {
    try {
      isLoading(true);
      await Future.wait([
        fetchHighScores(),
        fetchAnimalLeaderboard(),
      ]);
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchHighScores() async {
    try {
      final response = await http.get(
        Uri.parse('https://brute-ninja-api.onrender.com/api/leaderboard/high-score'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        highScores.value = data.map((item) => UserHighScore.fromJson(item)).toList();
      }
    } catch (e) {
      print('Error fetching high scores: $e');
    }
  }

  Future<void> fetchAnimalLeaderboard() async {
    try {
      final response = await http.get(
        Uri.parse('https://brute-ninja-api.onrender.com/api/leaderboard/animal-points'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        animalLeaderboard.value = data.map((item) => UserAnimalPoints.fromJson(item)).toList();
      }
    } catch (e) {
      print('Error fetching animal leaderboard: $e');
    }
  }

  @override
  void onClose() {
    socket.disconnect();
    super.onClose();
  }
}