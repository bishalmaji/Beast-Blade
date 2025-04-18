
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/controllers/auth_controller.dart';

class OTPScreen extends StatelessWidget {
  final TextEditingController _otpController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find();

    return Scaffold(
      appBar: AppBar(title: Text('Verify OTP')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text('Enter OTP sent to ${authController.verificationEmail}'),
            TextFormField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'OTP'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => authController.verifyOTP(_otpController.text),
              child: Text('Verify'),
            ),
          ],
        ),
      ),
    );
  }
}