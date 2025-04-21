// import 'package:animated_background/animated_background.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../core/controllers/auth_controller.dart';
// import '../core/widgets/glass_container.dart';
// import 'auth_screen.dart';
//
// class OTPScreen extends StatefulWidget {
//   @override
//   _OTPScreenState createState() => _OTPScreenState();
// }
//
// class _OTPScreenState extends State<OTPScreen> with SingleTickerProviderStateMixin {
//   final TextEditingController _otpController = TextEditingController();
//   late AuthController authController;
//
//   @override
//   void initState() {
//     super.initState();
//     authController = Get.find<AuthController>();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Verify OTP', style: TextStyle(color: Colors.white70)),
//         backgroundColor: Colors.black.withOpacity(0.3),
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: Colors.white70),
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: AnimatedBackground(
//         behaviour: RandomParticleBehaviour(
//           options: const ParticleOptions(
//             baseColor: Colors.deepPurple,
//             spawnOpacity: 0.0,
//             opacityChangeRate: 0.25,
//             minOpacity: 0.1,
//             maxOpacity: 0.3,
//             particleCount: 25,
//             spawnMaxRadius: 15.0,
//             spawnMaxSpeed: 100.0,
//             spawnMinSpeed: 30,
//             spawnMinRadius: 7.0,
//           ),
//         ),
//         vsync: this,
//         child: Center(
//           child: SingleChildScrollView(
//             child: GlassmorphicContainer(
//               width: MediaQuery.of(context).size.width * 0.9,
//               height: 400,
//               borderRadius: 20,
//               blur: 20,
//               border: 2,
//               linearGradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Colors.black.withOpacity(0.4),
//                   Colors.black.withOpacity(0.2),
//                 ],
//               ),
//               borderGradient: LinearGradient(
//                 colors: [
//                   Colors.white24,
//                   Colors.white24,
//                 ],
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(24.0),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       'Enter OTP sent to\n${authController.verificationEmail}',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: Colors.white70,
//                         fontSize: 16,
//                         height: 1.5,
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     // NeumorphicTextField(
//                     //   controller: _otpController,
//                     //   label: 'OTP Code',
//                     //   icon: Icons.sms,
//                     //   keyboardType: TextInputType.number,
//                     // ),
//                     const SizedBox(height: 30),
//                     Obx(() {
//                       return AnimatedContainer(
//                         duration: Duration(milliseconds: 300),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(15),
//                           gradient: LinearGradient(
//                             colors: [
//                               Colors.blueAccent,
//                               Colors.purpleAccent,
//                             ],
//                           ),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black26,
//                               blurRadius: authController.isLoading.value ? 0 : 10,
//                               offset: const Offset(0, 4),
//                             ),
//                           ],
//                         ),
//                         child: ElevatedButton(
//                           onPressed: authController.isLoading.value
//                               ? null
//                               : () => authController.verifyOTP(_otpController.text),
//                           style: ElevatedButton.styleFrom(
//                             minimumSize: Size(MediaQuery.of(context).size.width * 0.7, 50),
//                             backgroundColor: Colors.transparent,
//                             shadowColor: Colors.transparent,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(15),
//                             ),
//                           ),
//                           child: authController.isLoading.value
//                               ? CircularProgressIndicator(color: Colors.white)
//                               : Text(
//                             'Verify OTP',
//                             style: TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w600,
//                               letterSpacing: 1.1,
//                             ),
//                           ),
//                         ),
//                       );
//                     }),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:animated_background/animated_background.dart';
import 'package:lottie/lottie.dart';

import '../core/controllers/auth_controller.dart';
import '../core/widgets/glass_container.dart';
import 'auth_screen.dart';

class OTPScreen extends StatefulWidget {
  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> with TickerProviderStateMixin {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final AuthController authController;

  @override
  void initState() {
    authController = Get.put(AuthController());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade800,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade600,
              Colors.deepPurple.shade900,
            ],
          ),
        ),
        child: AnimatedBackground(
          behaviour: RacingLinesBehaviour(
            direction: LineDirection.Ttb,
            numLines: 25,
          ),
          vsync: this,
          child: Column(
            children: [
              _buildCustomAppBar(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: GlassmorphicContainer(
                      width: MediaQuery.of(context).size.width * 0.9,
                      height: 450,
                      borderRadius: 20,
                      blur: 10,
                      border: 2,
                      linearGradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.blue.withOpacity(0.4),
                          Colors.green.withOpacity(0.2),
                        ],
                      ),
                      borderGradient: LinearGradient(
                        colors: [
                          Colors.blue,
                          Colors.green,
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildAnimatedLogo(),
                              SizedBox(height: 30),
                              Text(
                                'Enter OTP sent to\n${authController.verificationEmail}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                              ),
                              SizedBox(height: 30),
                              NeumorphicTextField(
                                controller: _otpController,
                                label: 'OTP Code',
                                icon: Icons.sms,
                                keyboardType: TextInputType.number,
                                validator: (value) => value!.length != 6 ? 'Invalid OTP' : null,
                              ),
                              SizedBox(height: 30),
                              _buildVerifyButton(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomAppBar() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white70, size: 24),
            onPressed: () => Get.back(),
          ),
          Text(
            'Verify OTP',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return MouseRegion(
      onEnter: (_) => setState(() {}),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withOpacity(0.1),
              blurRadius: 15,
              spreadRadius: 2,
            )
          ],
        ),
        child: Lottie.asset(
          'assets/anim/cat.json',
          animate: true,
          repeat: true,
          reverse: true,
          frameRate: FrameRate(60),
        ),
      ),
    );
  }

  Widget _buildVerifyButton() {
    return Obx(() {
      return AnimatedContainer(
        duration: Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [
              Colors.green,
              Colors.greenAccent,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: authController.isLoading.value ? 0 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: authController.isLoading.value
              ? null
              : () {
            if (_formKey.currentState!.validate()) {
              authController.verifyOTP(_otpController.text);
            }
          },
          style: ElevatedButton.styleFrom(
            minimumSize: Size(MediaQuery.of(context).size.width * 0.7, 50),
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: authController.isLoading.value
              ? CircularProgressIndicator(color: Colors.black)
              : Text(
            'Verify OTP',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
              color: Colors.black87,
            ),
          ),
        ),
      );
    });
  }
}