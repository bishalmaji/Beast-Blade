//
// import 'package:clash_duo/core/controllers/auth_controller.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class AuthScreen extends StatefulWidget {
//   @override
//   _AuthScreenState createState() => _AuthScreenState();
// }
//
// class _AuthScreenState extends State<AuthScreen> {
//   final _formKey = GlobalKey<FormState>();
//   late final AuthController authController;
//   bool _isLogin = true;
//   String _email = '';
//   String _password = '';
//   String _username = '';
//
//   @override
//   void initState() {
//     authController = Get.put(AuthController());
//     super.initState();
//   }
//
//   Future<void> _submit() async {
//     if (!_formKey.currentState!.validate()) return;
//     _formKey.currentState!.save();
//
//     if (_isLogin) {
//       await authController.login(_email, _password);
//     } else {
//       await authController.register(_username, _email, _password);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: _isLogin,
//       child: Scaffold(
//         appBar: AppBar(
//           title: Text(_isLogin ? 'Login' : 'Register'),
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back),
//             onPressed: () {
//               if (!_isLogin) {
//                 setState(() => _isLogin = true);
//               } else {
//                 Get.back();
//               }
//             },
//           ),
//         ),
//         body: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Form(
//             key: _formKey,
//             child: SingleChildScrollView(
//                 child: Column(
//                     children: [
//                     if (!_isLogin)
//                 TextFormField(
//             decoration: InputDecoration(labelText: 'Username'),
//             validator: (value) =>
//             value!.isEmpty ? 'Required' : null,
//             onSaved: (value) => _username = value!,
//           ),
//           TextFormField(
//             decoration: InputDecoration(labelText: 'Email'),
//             keyboardType: TextInputType.emailAddress,
//             validator: (value) =>
//             !value!.contains('@') ? 'Invalid email' : null,
//             onSaved: (value) => _email = value!,
//           ),
//           TextFormField(
//             decoration: InputDecoration(labelText: 'Password'),
//             obscureText: true,
//             validator: (value) =>
//             value!.length < 6 ? 'Too short' : null,
//             onSaved: (value) => _password = value!,
//           ),
//           SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: _submit,
//             child: Text(_isLogin ? 'Login' : 'Register'),
//             style: ElevatedButton.styleFrom(
//               minimumSize: Size(double.infinity, 50),
//             ),),
//             TextButton(
//               onPressed: () => setState(() => _isLogin = !_isLogin),
//               child: Text(_isLogin
//                   ? 'Create new account'
//                   : 'Already have an account?'),
//             ),
//             ],
//           ),
//         ),
//       ),
//     ),
//     ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:clash_duo/core/controllers/auth_controller.dart';
import 'package:animated_background/animated_background.dart';

import '../core/controllers/music_controller.dart';
import '../core/widgets/glass_container.dart';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final AuthController authController;

  bool _isLogin = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();


  @override
  void initState() {
    authController = Get.put(AuthController());
    super.initState();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    authController.isLoading.value = true;
    try {
      if (_isLogin) {
        await authController.login(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      } else {
        await authController.register(
          _usernameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      }
    } finally {
      authController.isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'Login' : 'Register',
            style: TextStyle(color: Colors.white70)),
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white70),
          onPressed: () => _isLogin ? Get.back() : setState(() => _isLogin = true),
        ),
      ),
      body: AnimatedBackground(
        behaviour: RandomParticleBehaviour(
          options: const ParticleOptions(
            baseColor: Colors.deepPurple,
            spawnOpacity: 0.0,
            opacityChangeRate: 0.25,
            minOpacity: 0.1,
            maxOpacity: 0.3,
            particleCount: 25,
            spawnMaxRadius: 15.0,
            spawnMaxSpeed: 100.0,
            spawnMinSpeed: 30,
            spawnMinRadius: 7.0,
          ),
        ),
        vsync: this,
        child: Center(
          child: SingleChildScrollView(
            child: GlassmorphicContainer(
              width: MediaQuery.of(context).size.width * 0.9,
              height: _isLogin ? 500 : 600,
              borderRadius: 20,
              blur: 20,
              border: 2,
              linearGradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.2),
                ],
              ),
              borderGradient: LinearGradient(
                colors: [
                  Colors.white24,
                  Colors.white24,
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1.0, 0.0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      );
                    },
                    child: _isLogin ? _buildLoginForm() : _buildRegisterForm(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      key: const ValueKey('login'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLogo(),
        const SizedBox(height: 30),
        _buildEmailField(),
        const SizedBox(height: 20),
        _buildPasswordField(),
        const SizedBox(height: 30),
        _buildSubmitButton(),
        const SizedBox(height: 20),
        _buildToggleButton(),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      key: const ValueKey('register'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLogo(),
        const SizedBox(height: 20),
        _buildUsernameField(),
        const SizedBox(height: 20),
        _buildEmailField(),
        const SizedBox(height: 20),
        _buildPasswordField(),
        const SizedBox(height: 30),
        _buildSubmitButton(),
        const SizedBox(height: 15),
        _buildToggleButton(),
      ],
    );
  }

  Widget _buildLogo() {
    return Hero(
      tag: 'logo',
      child: Image.asset(
        'assets/images/game_logo.png',
        height: 80,
        filterQuality: FilterQuality.high,
      ),
    );
  }

  Widget _buildUsernameField() {
    return NeumorphicTextField(
      controller: _usernameController,
      label: 'Username',
      icon: Icons.person,
      validator: (value) => value!.isEmpty ? 'Required' : null,
      keyboardType: TextInputType.text,
    );
  }

  Widget _buildEmailField() {
    return NeumorphicTextField(
      controller: _emailController,
      label: 'Email',
      icon: Icons.email,
      validator: (value) => !value!.contains('@') ? 'Invalid email' : null,
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget _buildPasswordField() {
    return NeumorphicTextField(
      controller: _passwordController,
      label: 'Password',
      icon: Icons.lock,
      obscureText: true,
      validator: (value) => value!.length < 6 ? 'Too short' : null,
      keyboardType: TextInputType.text,
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() {
      return AnimatedContainer(
        duration: Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: [
              Colors.blueAccent,
              Colors.purpleAccent,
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
          onPressed: authController.isLoading.value ? null : _submit,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(MediaQuery.of(context).size.width * 0.7, 50),
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: authController.isLoading.value
              ? CircularProgressIndicator(color: Colors.white)
              : Text(
            _isLogin ? 'Login' : 'Register',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildToggleButton() {
    return TextButton(
      onPressed: () => setState(() => _isLogin = !_isLogin),
      style: TextButton.styleFrom(
        foregroundColor: Colors.white70,
        splashFactory: InkRipple.splashFactory,
      ),
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: 300),
        child: Text(
          _isLogin ? 'Create New Account' : 'Already Have an Account?',
          key: ValueKey(_isLogin),
          style: TextStyle(
            decoration: TextDecoration.underline,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class NeumorphicTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final String? Function(String?)? validator;
  final  TextInputType keyboardType;
  const NeumorphicTextField({
    required this.label,
    required this.icon,
    this.controller,
    this.obscureText = false,
    this.validator,required this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        validator: validator,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white70),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white54, width: 1),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.redAccent),
          ),
          errorStyle: TextStyle(color: Colors.redAccent),
          contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
      ),
    );
  }
}