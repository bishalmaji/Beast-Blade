import 'package:clash_duo/app_theme.dart';
import 'package:clash_duo/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/main_menu2.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(Duration(seconds: 2)); // Splash duration
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.authToken);
    // print("token=${token}");
    // final username = prefs.getString(AppConstants.username);


    if(token!=null)
    {
      Get.offAll(() =>  MainMenu2( token: token,));
    }
    else{
      Get.offAll(() =>  MainMenu2( token: "",));


    }
  }
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppTheme.logoBgColor,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: EdgeInsets.only(bottom: 200),
              child: Hero(
                tag: 'logo',
                child: Image.asset(
                  'assets/images/logo.png',
                  height: 300,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 300),
              child: CircularProgressIndicator(color: Colors.white,),
            ),
          ),
        ],
      ),
    );
  }

}