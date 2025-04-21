import 'dart:math';

import 'package:clash_duo/app_theme.dart';
import 'package:clash_duo/core/controllers/auth_controller.dart';
import 'package:clash_duo/core/controllers/leaderboard_controller.dart';
import 'package:clash_duo/core/widgets/glass_container.dart';
import 'package:faker/faker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../core/models/user_model.dart';
import 'auth_screen.dart';

class ProfilePage extends StatefulWidget {
  final User user;

  const ProfilePage({Key? key, required this.user}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _usernameController;
  bool _isEditingUsername = false;

   late final AuthController authController;

  late String profileImage;
  late String userNam;
  @override
  void initState() {
    super.initState();
    authController=Get.put(AuthController());
    profileImage=widget.user.userImage??'https://api.dicebear.com/7.x/adventurer/svg?seed=${widget.user.username}&backgroundType=gradientLinear&backgroundColor=448aff,2196f3';
    userNam=widget.user.username;
    _usernameController = TextEditingController(text:widget.user.username);

  }

  Future<void> fillUserData() async {
      final prefs = await SharedPreferences.getInstance();
      final uname= prefs.getString(AppConstants.username)??'';
      userNam=uname;
  }
  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.purple,
                    Colors.deepPurple.shade900,
                  ],
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildCustomAppBar(),
                const SizedBox(height: 20),
                _buildProfilePicture(),
                const SizedBox(height: 20),
                _buildUsernameSection(),
                _buildEmailSection(),
                const SizedBox(height: 20),
                // const SizedBox(height: 30),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0,horizontal: 16),
                    child: Text(
                      'Highest Score: ${widget.user.highestScore}',
                      style: TextStyle(fontSize: 18,color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                _buildPointsCard(),
                const SizedBox(height: 30),
                _buildChangePasswordButton(),
                const SizedBox(height: 20),
                _buildLogoutButton(),
                const SizedBox(height: 40),



              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildCustomAppBar() {
    return Row(
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
         color: Colors.white,
         size: 24),
          onPressed: () {
            Get.back();
          },
        ),
        AnimatedSwitcher(
          duration: Duration(milliseconds: 300),
          child: Text(
            'Profile',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfilePicture() {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
          radius: 50,
          backgroundColor: Colors.grey.shade300,
          child: ClipOval(
            child: SizedBox.fromSize(
              size: const Size(200, 200),
              child: SvgPicture.network(
                profileImage,
                placeholderBuilder: (context) => const CircularProgressIndicator(),
                semanticsLabel: 'User img',
                fit: BoxFit.cover,
              ),
            ),
          ),
              ),
          Positioned(bottom:-5,right:-10,child:
          IconButton(onPressed: () {
            showChangeImageSheet(
              context,
              onSuccess: (changedStr) async {
                setState(() {
                  profileImage=changedStr;
                });
                final leaderboardController = Get.find<LeaderboardController>();
                await leaderboardController.fetchUserData();
                await leaderboardController.fetchAnimalLeaderboard();

              },
              onError: () {
                Get.snackbar('Fail', "fail to change!");
              },
              currentUserName: widget.user.username,
              currentUserImage:widget.user.userImage??profileImage,
            );
          },
    icon: Icon(Icons.change_circle,size: 30,color: Colors.white,),),
          ),
        ],
      ),
    );
  }

  Widget _buildUsernameSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (_isEditingUsername)
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white70, width: 1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: TextField(
                        cursorColor: Colors.white,
                        controller: _usernameController,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Enter username',
                          hintStyle: TextStyle(color: Colors.white54),
                          iconColor: Colors.white,
                          labelStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: EdgeInsets.all(8),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: const Icon(Icons.verified_user, color: Colors.white),
                    ),
                    SizedBox(width: 8),
                    Text(
                      userNam,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
          ],
        ),
        authController.isUserNameLoading.value && _isEditingUsername
            ? CircularProgressIndicator()
            : IconButton(
          icon: authController.isUserNameLoading.value && _isEditingUsername
              ? const CircularProgressIndicator()
              : Icon(
            _isEditingUsername ? Icons.check : Icons.edit,
            color: Colors.white,
          ),
          onPressed: () async {
            FocusScope.of(context).unfocus();
            if (_isEditingUsername) {
              // Show confirmation dialog before changing username
              bool? shouldProceed = await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    title: const Text(
                      "Confirm Username Change",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    content: const Text(
                      "Changing your username will also update your avatar. "
                          "You can still customize your avatar later.\n\n"
                          "Do you want to proceed?",
                      style: TextStyle(fontSize: 16),
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text(
                          "Cancel",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text(
                          "Proceed",
                          style: TextStyle(color: Colors.blue),
                        ),
                      ),
                    ],
                  );
                },
              );

              if (shouldProceed != true) {
                return; // User canceled the operation
              }

              // Attempt to update the username
              final newUsername = _usernameController.text.trim();
              final success = await authController.updateUsername(newUsername);

              if (success) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(AppConstants.username, newUsername);
                await fillUserData();

                final leaderboardController = Get.find<LeaderboardController>();
                await leaderboardController.fetchUserData();
                await leaderboardController.fetchAnimalLeaderboard();

                setState(() {
                  profileImage = leaderboardController.currentUser.value.userImage ??
                      'https://api.dicebear.com/7.x/adventurer/svg?seed=$newUsername&backgroundType=gradientLinear&backgroundColor=448aff,2196f3';
                });
              }
            }

            // Toggle edit mode
            setState(() {
              _isEditingUsername = !_isEditingUsername;
            });
          },
        )

      ],
    );
  }
  Widget _buildChangePasswordButton() {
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
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: (){

          showChangePasswordSheet(
            context,
            onSuccess: () {
              Get.snackbar('Success', 'Password changed successfully!');
            },
            onError: (error) {
              Get.snackbar('Fail', error);
            },
          );
          },
        style: ElevatedButton.styleFrom(
          minimumSize: Size(MediaQuery.of(context).size.width*0.84, 50),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child:
        // authController.isLoading.value
        //     ? CircularProgressIndicator(color: Colors.black) :
        Text(
          'Change Password',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
              color: Colors.black87
          ),
        ),
      ),
    );
    // return Obx(() {
    //   return AnimatedContainer(
    //     duration: Duration(milliseconds: 300),
    //     decoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(15),
    //       gradient: LinearGradient(
    //         colors: [
    //           Colors.green,
    //           Colors.greenAccent,
    //         ],
    //       ),
    //       boxShadow: [
    //         BoxShadow(
    //           color: Colors.black26,
    //           blurRadius: 10,
    //           offset: const Offset(0, 4),
    //         ),
    //       ],
    //     ),
    //     child: ElevatedButton(
    //       onPressed: (){
    //
    //       },
    //       style: ElevatedButton.styleFrom(
    //         minimumSize: Size(MediaQuery.of(context).size.width * 0.7, 50),
    //         backgroundColor: Colors.transparent,
    //         shadowColor: Colors.transparent,
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(15),
    //         ),
    //       ),
    //       child:
    //       // authController.isLoading.value
    //       //     ? CircularProgressIndicator(color: Colors.black) :
    //       Text(
    //         'Change Password',
    //         style: TextStyle(
    //             fontSize: 18,
    //             fontWeight: FontWeight.w600,
    //             letterSpacing: 1.1,
    //             color: Colors.black87
    //         ),
    //       ),
    //     ),
    //   );
    // });
  }
  Widget _buildLogoutButton() {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          colors: [
            Colors.red,
            Colors.redAccent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () async {

          bool? shouldProceed = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                title: const Text(
                  "Logout",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                content: const Text(
                  "Are you sure you want to logout?",
                  style: TextStyle(fontSize: 16),
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text(
                      "Logout",
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              );
            },
          );

          if (shouldProceed != true) {
            print("shouldProceed");
            return; // User canceled the operation
          }
          print("yysss");
          authController.logout();
          // Get.offAll(() => MainMenu2(token: '',));
        },
        style: ElevatedButton.styleFrom(
          minimumSize: Size(MediaQuery.of(context).size.width*0.84, 50),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child:
        // authController.isLoading.value
        //     ? CircularProgressIndicator(color: Colors.black) :
        Text(
          'Logout',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
              color: Colors.black87
          ),
        ),
      ),
    );
    // return Obx(() {
    //   return AnimatedContainer(
    //     duration: Duration(milliseconds: 300),
    //     decoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(15),
    //       gradient: LinearGradient(
    //         colors: [
    //           Colors.green,
    //           Colors.greenAccent,
    //         ],
    //       ),
    //       boxShadow: [
    //         BoxShadow(
    //           color: Colors.black26,
    //           blurRadius: 10,
    //           offset: const Offset(0, 4),
    //         ),
    //       ],
    //     ),
    //     child: ElevatedButton(
    //       onPressed: (){
    //
    //       },
    //       style: ElevatedButton.styleFrom(
    //         minimumSize: Size(MediaQuery.of(context).size.width * 0.7, 50),
    //         backgroundColor: Colors.transparent,
    //         shadowColor: Colors.transparent,
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(15),
    //         ),
    //       ),
    //       child:
    //       // authController.isLoading.value
    //       //     ? CircularProgressIndicator(color: Colors.black) :
    //       Text(
    //         'Change Password',
    //         style: TextStyle(
    //             fontSize: 18,
    //             fontWeight: FontWeight.w600,
    //             letterSpacing: 1.1,
    //             color: Colors.black87
    //         ),
    //       ),
    //     ),
    //   );
    // });
  }





  Widget _buildEmailSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.email, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.user.email,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white, // <-- Email text color
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Email address',
                  style: TextStyle(
                    color: Colors.white70, // <-- Subtitle color
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildPointsCard() {
    return GlassmorphicContainer(
      width: MediaQuery.of(context).size.width * 0.9,
      height: 270,
      borderRadius: 20,
      blur: 10,
      border: 2,
      linearGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.black87.withOpacity(0.2),
          Colors.black.withOpacity(0.4),

        ],
      ),
      borderGradient: LinearGradient(
        colors: [
          Colors.black87,
          Colors.black,
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Animal Kill Points',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.white),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.count(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                crossAxisCount: 2,
                childAspectRatio: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: widget.user.animalPoints.entries.map((entry) {
                  return Row(
                    children: [
                      _getAnimalIcon(entry.key),
                      const SizedBox(width: 10),
                      Text(
                        entry.value.toString(),
              
                        style: const TextStyle(fontSize: 16,color: Colors.white,overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getAnimalIcon(String animal) {
    switch (animal) {
      case 'horse':
        return const Text('🐎', style: TextStyle(fontSize: 24));
      case 'pig':
        return const Text('🐖', style: TextStyle(fontSize: 24));
      case 'sheep':
        return const Text('🐑', style: TextStyle(fontSize: 24));
      case 'chicken':
        return const Text('🐔', style: TextStyle(fontSize: 24));
      case 'insect':
        return const Text('🦗', style: TextStyle(fontSize: 24));
      default:
        return const Icon(Icons.pets);
    }
  }
  // void _showChangePasswordSheet(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (context) => Container(
  //       height: MediaQuery.of(context).size.height * 0.5,
  //       decoration: BoxDecoration(
  //         gradient: LinearGradient(
  //           begin: Alignment.topCenter,
  //           end: Alignment.bottomCenter,
  //           colors: [
  //             Colors.deepPurple.shade800.withOpacity(0.95),
  //             Colors.deepPurple.shade900.withOpacity(0.95),
  //           ],
  //         ),
  //         borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
  //       ),
  //       child: Padding(
  //         padding: const EdgeInsets.all(20.0),
  //         child: Column(
  //           children: [
  //             // Drag handle
  //             Center(
  //               child: Container(
  //                 width: 60,
  //                 height: 4,
  //                 decoration: BoxDecoration(
  //                   color: Colors.white54,
  //                   borderRadius: BorderRadius.circular(2),
  //                 ),
  //               ),
  //             ),
  //             SizedBox(height: 20),
  //             Text('Change Password',
  //                 style: TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 24,
  //                     fontWeight: FontWeight.bold,
  //                     letterSpacing: 1.5)),
  //             SizedBox(height: 30),
  //             NeumorphicTextField(
  //               // controller: _newPasswordController,
  //               label: 'Old Password',
  //               icon: Icons.lock,
  //               obscureText: false,
  //               validator: (value) => value!.length < 6 ? 'Too short' : null,
  //               keyboardType: TextInputType.text,
  //             ),
  //
  //             SizedBox(height: 20,),
  //             NeumorphicTextField(
  //               // controller: _oldPasswordController,
  //               label: 'New Password',
  //               icon: Icons.lock,
  //               obscureText: true,
  //               validator: (value) => value!.length < 6 ? 'Too short' : null,
  //               keyboardType: TextInputType.text,
  //             ),
  //             SizedBox(height: 40,),
  //             _buildSubmitButton(),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
  // Widget _buildSubmitButton() {
  //   return AnimatedContainer(
  //     duration: Duration(milliseconds: 300),
  //     decoration: BoxDecoration(
  //       borderRadius: BorderRadius.circular(15),
  //       gradient: LinearGradient(
  //         colors: [
  //           Colors.green,
  //           Colors.greenAccent,
  //         ],
  //       ),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black26,
  //           blurRadius: 10,
  //           offset: const Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: ElevatedButton(
  //       // onPressed: authController.isLoading.value ? null : _submit,
  //       style: ElevatedButton.styleFrom(
  //         minimumSize: Size(MediaQuery.of(context).size.width * 0.8, 50),
  //         backgroundColor: Colors.transparent,
  //         shadowColor: Colors.transparent,
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(15),
  //         ),
  //       ),
  //       onPressed: () {
  //         authController.changePassword(oldPassword, newPassword)
  //       },
  //       child:
  //       // authController.isLoading.value
  //       //     ? CircularProgressIndicator(color: Colors.black)
  //       //     :
  //       Text(
  //         "Submit",
  //         style: TextStyle(
  //             fontSize: 18,
  //             fontWeight: FontWeight.w600,
  //             letterSpacing: 1.1,
  //             color: Colors.black87
  //         ),
  //       ),
  //     ),
  //   );
  // }
  void showChangePasswordSheet(
      BuildContext context, {
        VoidCallback? onSuccess,
        Function(String)? onError,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangePasswordSheet(
        onSuccess: onSuccess,
        onError: onError,
      ),
    );
  }
  void showChangeImageSheet(
      BuildContext context, {
        Function(String)? onSuccess,
         VoidCallback? onError, required String currentUserName, required String currentUserImage,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeImageSheet(
        onSuccess: onSuccess,
        onError: onError, currentUserName: currentUserName,
        currentUserImage: currentUserImage,
      ),
    );
  }

}



class ChangePasswordSheet extends StatefulWidget {
  final VoidCallback? onSuccess;
  final Function(String)? onError;

  const ChangePasswordSheet({
    super.key,
    this.onSuccess,
    this.onError,
  });

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }
  Future<void> _submitChangePassword() async {
    if (_formKey.currentState!.validate()) {
      try {
        final response = await _authController.changePassword(
          _oldPasswordController.text,
          _newPasswordController.text,
        );

        if (response) { // Assuming changePassword now returns bool
          widget.onSuccess?.call();
          if (mounted) Navigator.of(context).pop();
        }
      } catch (e) {
        widget.onError?.call(e.toString());
      }
    }
  }
  // Future<void> _submitChangePassword() async {
  //   if (_formKey.currentState!.validate()) {
  //     await _authController.changePassword(
  //       _oldPasswordController.text,
  //       _newPasswordController.text,
  //     );
  //
  //     Future.delayed(Duration(milliseconds: 300)).then((onValue){
  //       // Close the bottom sheet after successful password change
  //       if (!_authController.isLoading.value) {
  //         Navigator.of(context).pop();
  //       }
  //     });
  //
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65, // Increased height
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.deepPurple.shade800.withOpacity(0.95),
            Colors.deepPurple.shade900.withOpacity(0.95),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Change Password',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 20),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      NeumorphicTextField(
                        controller: _oldPasswordController,
                        label: 'Old Password',
                        icon: Icons.lock,
                        obscureText: true,
                        validator: _validatePassword,
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: 20),
                      NeumorphicTextField(
                        controller: _newPasswordController,
                        label: 'New Password',
                        icon: Icons.lock_outline,
                        obscureText: true,
                        validator: _validatePassword,
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: 20),
                      NeumorphicTextField(
                        controller: _confirmPasswordController,
                        label: 'Confirm New Password',
                        icon: Icons.lock_reset,
                        obscureText: true,
                        validator: _validateConfirmPassword,
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: 30),
                      Obx(() =>  ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(MediaQuery.of(context).size.width * 0.8, 50),
                          backgroundColor: Colors.deepPurpleAccent,
                          shadowColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: () {
                          _submitChangePassword();
                        },
                        child:
                        _authController.isLoading.value
                            ? CircularProgressIndicator(color: Colors.black)
                            :
                        Text(
                          "Submit",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.1,
                              color: Colors.black87
                          ),
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChangeImageSheet extends StatefulWidget {
  final VoidCallback? onError;
  final Function(String)? onSuccess;

  final String currentUserName;
  final String currentUserImage;


  const ChangeImageSheet({
    super.key,
    this.onSuccess,
    this.onError,
    required this.currentUserName,
    required this.currentUserImage,

  });

  @override
  State<ChangeImageSheet> createState() => _ChangeImageSheetState();
}

class _ChangeImageSheetState extends State<ChangeImageSheet> {

  final AuthController _authController = Get.find<AuthController>();
 String color1Str='448aff';
  String color2Str='2196f3';
  String nameX='';
  String imageUrlX='';
  @override
  void dispose() {
    super.dispose();
  }

  String get _currentImageUrl =>
      'https://api.dicebear.com/7.x/adventurer/svg?seed=$nameX&backgroundType=gradientLinear&backgroundColor=$color1Str,$color2Str';

  Future<void> _submitChangeImageUrl() async {
    final imageUrl = _currentImageUrl; // Generate URL with current state
    final stat = await _authController.updateUserImage(imageUrl);
    if (stat) {
      widget.onSuccess?.call(imageUrl);
      if (mounted) Navigator.of(context).pop();
    } else {
      widget.onError?.call();
      if (mounted) Navigator.of(context).pop();
    }
  }
  // Parse the current image URL to extract parameters
  void _parseCurrentImageUrl() {
    try {
      final uri = Uri.parse(widget.currentUserImage);
      final params = uri.queryParameters;

      // Extract name (seed parameter)
      nameX = params['seed'] ?? widget.currentUserName;

      // Extract colors (backgroundType is gradientLinear)
      if (params.containsKey('backgroundColor')) {
        final colors = params['backgroundColor']?.split(',');
        if (colors != null && colors.length >= 2) {
          color1Str = colors[0];
          color2Str = colors[1];
        }
      }
    } catch (e) {
      // If parsing fails, use defaults
      nameX = widget.currentUserName;
      color1Str = '448aff';
      color2Str = '2196f3';
    }
  }

  @override
  void initState() {
    _parseCurrentImageUrl();
    super.initState();
  }
 Future<String> getFirstNameWithoutPrefix() async {
   final faker = Faker();
   final fullName = faker.person.name();

   // List of possible prefixes to remove
   const prefixes = ['Mr.', 'Mrs.', 'Ms.', 'Dr.', 'Prof.', 'Miss'];

   // Split the full name into parts
   final parts = fullName.split(' ');

   // Remove any prefixes
   final filteredParts = parts.where((part) => !prefixes.contains(part)).toList();
   String nameX=filteredParts.isNotEmpty ? filteredParts.first : '';
   bool stat= await _authController.checkUsernameAvailability(nameX);
   if(!stat){
     nameX='$nameX${Random().nextInt(999999)}';
   }
   // Return the first name or empty string if none
   return nameX;
 }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.deepPurple.shade800.withOpacity(0.95),
            Colors.deepPurple.shade900.withOpacity(0.95),
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Change Avatar',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5)),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey.shade300,
              child: ClipOval(
                child: SizedBox.fromSize(
                  size: const Size(200, 200),
                  child: SvgPicture.network(
                    _currentImageUrl, // Dynamically generated URL
                    placeholderBuilder: (context) => const CircularProgressIndicator(),
                    semanticsLabel: 'User Image',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            TextButton(
                onPressed: () async {
                  String namxtmp = await getFirstNameWithoutPrefix();
                  setState(() {
                    nameX = namxtmp; // Triggers rebuild with new name
                  });
                },

                child: Text("Change Avatar")),

            // GestureDetector(onTap:() async {
            //   String namxtmp=await getFirstNameWithoutPrefix();
            //   setState(() {
            //     nameX=namxtmp;
            //   });
            // },child: Text("Change Avatar")),
            //
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        "Primary Color",
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 100,
                        child: BlockPicker(
                          pickerColor: AppTheme.primaryColor,
                          onColorChanged: (color) => setState(() {
                            color1Str = color.value.toRadixString(16).substring(2);
                          }),
                          availableColors: const [
                            Colors.blue,
                            Colors.green,
                            Colors.red,
                            Colors.purple,
                            Colors.orange,
                            Colors.pink,
                            Colors.teal,
                            Colors.white,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        "Secondary Color",
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 100,
                        child: BlockPicker(
                          pickerColor: AppTheme.primaryColor,
                          onColorChanged: (color) => setState(() {
                            color2Str = color.value.toRadixString(16).substring(2);
                          }),
                          availableColors: const [
                            Colors.blueAccent,
                            Colors.greenAccent,
                            Colors.redAccent,
                            Colors.purpleAccent,
                            Colors.orangeAccent,
                            Colors.pinkAccent,
                            Colors.tealAccent,
                            Colors.white,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Obx(() =>
            //
            //
            // ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(MediaQuery.of(context).size.width * 0.8, 50),
                backgroundColor: Colors.deepPurpleAccent,
                shadowColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                _submitChangeImageUrl();
              },
              child:
              _authController.isLoading.value
                  ? CircularProgressIndicator(color: Colors.black)
                  :
              Text(
                "Update",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                    color: Colors.black87
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }


}

