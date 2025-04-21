import 'package:clash_duo/core/constants.dart';
import 'package:clash_duo/core/controllers/music_controller.dart';
import 'package:clash_duo/screens/auth_screen.dart';
import 'package:clash_duo/screens/otp_screen.dart';
import 'package:clash_duo/screens/splash_screen.dart';
import 'package:clash_duo/utils/high_score_manager.dart';
import 'package:clash_duo/widgets/main_menu2.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'game_controller.dart';
import 'leaderboard_controller.dart';

class AuthController extends GetxController {
  final RxString authToken = ''.obs;
  final RxString userName = ''.obs;

  final RxString verificationEmail = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isUserNameLoading = false.obs;


  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse('https://brute-ninja-api.onrender.com/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        authToken.value = data['token'];
        userName.value = data['user']['username'];
        int hsRemote=data['user']['highestScore'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.authToken, authToken.value);
        await prefs.setString(AppConstants.username, userName.value);

        int hsLocal=await HighScoreManager.getHighScore(AppConstants.bruteNinjaHighScore);

        if(hsLocal>hsRemote){
          LeaderboardController leaderboardController = await Get.put(LeaderboardController());
          await leaderboardController.updateHighScore(hsLocal);
          Get.offAll(() => MainMenu2(token: authToken.value,));
        }else{
          Get.offAll(() => MainMenu2(token: authToken.value,));
        }
      } else {
        Get.snackbar('Error', 'Invalid credentials${response.body}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Connection failed: $e');
    }finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String username, String email, String password) async {
    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('https://brute-ninja-api.onrender.com/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'email': email, 'password': password}),
      );

      if (response.statusCode == 201) {
        verificationEmail.value = email;
        Get.to(() => OTPScreen());
      } else {
        Get.snackbar('Error', 'Registration failed: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Connection failed: $e');
    }
    finally {
      isLoading.value = false;
    }
  }

  // Future<void> changePassword(String oldPassword, String newPassword) async {
  //   isLoading.value = true;
  //   final prefs = await SharedPreferences.getInstance();
  //   final tokenX=prefs.getString(AppConstants.authToken)??"";
  //   try {
  //     final response = await http.post(
  //       Uri.parse('https://brute-ninja-api.onrender.com/api/auth/change-password'),
  //       headers: {'Content-Type': 'application/json','x-auth-token':tokenX},
  //       body: jsonEncode({'oldPassword': oldPassword, 'newPassword': newPassword,}),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       Get.snackbar('Success', 'Password Changed Successfully!');
  //       Get.back();
  //     }
  //     print("reddddssppp-${response.body}");
  //   } catch (e) {
  //     print("error=$e");
  //     Get.snackbar('Error', 'Something went wrong');
  //   }
  //   finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    isLoading.value = true;
    final prefs = await SharedPreferences.getInstance();
    final tokenX = prefs.getString(AppConstants.authToken) ?? "";

    try {
      final response = await http.post(
        Uri.parse('https://brute-ninja-api.onrender.com/api/auth/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': tokenX,
        },
        body: jsonEncode({
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        }),
      );

      // print("reddddssppp-${response.body}");

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      // print("error=$e");
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }
  Future<bool> checkUsernameAvailability(String username) async {
    isLoading.value = true;
    try {
      final uri = Uri.parse(
          'https://brute-ninja-api.onrender.com/api/auth/check-username'
      ).replace(queryParameters: {'username': username});

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        isLoading.value = false;
        return data['available'];
      } else {
        isLoading.value = false;
        return false;
      }
    } catch (e) {
      isLoading.value = false;
      return false;
    }
  }
  Future<bool> updateUsername(String newUsername) async {
    isUserNameLoading.value = true;
    final prefs = await SharedPreferences.getInstance();
    final tokenX=prefs.getString(AppConstants.authToken)??"";
    try {
      final response = await http.put(
        Uri.parse('https://brute-ninja-api.onrender.com/api/auth/update-username'),
        headers: {'Content-Type': 'application/json','x-auth-token':tokenX},
        body: jsonEncode({'newUsername': newUsername,}),
      );

      if (response.statusCode == 200) {
        isUserNameLoading.value = false;
        Get.snackbar('Success', 'Username Updated!');
        return true;

      }else{
        isUserNameLoading.value = false;
        final bodyJson=json.decode(response.body);
        final errMsg=bodyJson['message'];
        Get.snackbar('Error', errMsg);

        return false;
      }
    } catch (e) {
      isUserNameLoading.value = false;
      Get.snackbar('Error', 'Something went wrong$e');
      return false;
    }

  }
  Future<bool> updateUserImage(String imageUrl) async {
    isLoading.value = true;
    final prefs = await SharedPreferences.getInstance();
    final tokenX=prefs.getString(AppConstants.authToken)??"";
    try {
      final response = await http.put(
        Uri.parse('https://brute-ninja-api.onrender.com/api/auth/update-image'),
        headers: {'Content-Type': 'application/json','x-auth-token':tokenX},
        body: jsonEncode({'imageUrl': imageUrl,}),
      );

      if (response.statusCode == 200) {
        isLoading.value = false;
        return true;

      }else{
        isLoading.value = false;
        // print(response.body);
        return false;
      }
    } catch (e) {
      // print("update error==$e");
      isLoading.value = false;
      return false;
    }

  }

  Future<void> verifyOTP(String otp) async {
    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('https://brute-ninja-api.onrender.com/api/auth/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': verificationEmail.value, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        Get.offAll(() => AuthScreen());
        Get.snackbar('Success', 'Email verified! Please login');
      } else {
        Get.snackbar('Error', 'Invalid OTP');
      }
    } catch (e) {
      Get.snackbar('Error', 'Connection failed');
    }
    finally {
      isLoading.value = false;
    }
  }
  Future<void> logout() async {
    try {
      // Stop all music first
      final musicController = Get.find<MusicController>();
      musicController.onClose();
      // await FlameAudio.bgm.stop();
      // await musicController.stopAllSfxAndResumeBgm();


      // Clear shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.authToken);
      await prefs.remove(AppConstants.username);

      // Reset and dispose controllers
      if (Get.isRegistered<LeaderboardController>()) {
        final leaderboardController = Get.find<LeaderboardController>();
        leaderboardController.currentUser.value = User(username: '', email: '');
        leaderboardController.socket.disconnect();
        Get.delete<LeaderboardController>(force: true);
      }

      if (Get.isRegistered<GameController>()) {
        Get.delete<GameController>(force: true);
      }

      // Reset auth state
      authToken.value = '';
      userName.value = '';

      // Clear all routes and go to auth screen
      Get.offAll(() => MainMenu2(token: ''));

      // Optional: Clear all GetX controllers (use with caution)
      Get.reset();

    } catch (e) {
      // Clear shared preferences
      // final prefs = await SharedPreferences.getInstance();
      // await prefs.remove(AppConstants.authToken);
      // await prefs.remove(AppConstants.username);
      // Get.offAll(() => MainMenu2(token: ''));

      // Get.offAll(() => AuthScreen(), predicate: (route) => false);
    }
  }
}