
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:clash_duo/core/controllers/auth_controller.dart';
import 'package:animated_background/animated_background.dart';
import 'package:lottie/lottie.dart';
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
        // print("pass${_emailController.text.trim()},${_passwordController.text.trim()}");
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text("*Due to a technical issue, your OTP may have been filtered to spam. Please check your spam/junk folder.",style: TextStyle(color: Colors.redAccent),),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: GlassmorphicContainer(
                      width: MediaQuery.of(context).size.width * 0.9,
                      height: _isLogin ? 500 : 600,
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
            onPressed: () {
              if (_isLogin) Get.back();
              else setState(() => _isLogin = true);
            },
          ),
          AnimatedSwitcher(
            duration: Duration(milliseconds: 300),
            child: Text(
              _isLogin ? 'Welcome Back!' : 'Create Account',
              key: ValueKey(_isLogin),
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildLoginForm() {
    return Column(
      key: const ValueKey('login'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAnimatedLogo(),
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
        _buildAnimatedLogo(),
        const SizedBox(height: 20),
        _buildEmailField(),
        const SizedBox(height: 20),
        _buildUsernameField(),
        const SizedBox(height: 20),
        _buildPasswordField(),
        const SizedBox(height: 30),
        _buildSubmitButton(),
        const SizedBox(height: 15),
        _buildToggleButton(),
      ],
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
              ? CircularProgressIndicator(color: Colors.black)
              : Text(
            _isLogin ? 'Login' : 'Register',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
              color: Colors.black87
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
            decorationColor: Colors.white70,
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