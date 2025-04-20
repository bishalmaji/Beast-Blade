import 'package:clash_duo/core/constants.dart';
import 'package:clash_duo/screens/auth_screen.dart';
import 'package:clash_duo/screens/otp_screen.dart';
import 'package:clash_duo/widgets/main_menu2.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final RxString authToken = ''.obs;
  final RxString userName = ''.obs;

  final RxString verificationEmail = ''.obs;
  final RxBool isLoading = false.obs;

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

        print("username--------${userName.value}");
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.authToken, authToken.value);
        await prefs.setString(AppConstants.username, userName.value);

        Get.offAll(() => MainMenu2(token: authToken.value,));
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
        Get.snackbar('Error', 'Invalid OTP: ${response.body}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Connection failed: $e');
    }
    finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.authToken);
    await prefs.remove(AppConstants.username);
    authToken.value = '';
    userName.value='';
    Get.offAll(() => AuthScreen());
  }
}