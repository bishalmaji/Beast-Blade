// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:flutter_colorpicker/flutter_colorpicker.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:faker/faker.dart';
//
// void main() {
//   runApp(const MaterialApp(home: AvatarPage()));
// }
//
// class AvatarPage extends StatelessWidget {
//   const AvatarPage({super.key});
//
//   Future<void> _openColorPicker(BuildContext context) async {
//     final avatarUrl = await showDialog<String>(
//       context: context,
//       builder: (context) => const AvatarColorPickerDialog(),
//     );
//
//     if (avatarUrl != null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Generated URL:\n$avatarUrl')),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Avatar Generator')),
//       body: Center(
//         child: ElevatedButton(
//           onPressed: () => _openColorPicker(context),
//           child: const Text('Pick Avatar Colors & Name'),
//         ),
//       ),
//     );
//   }
// }
//
// class AvatarColorPickerDialog extends StatefulWidget {
//   const AvatarColorPickerDialog({super.key});
//
//   @override
//   State<AvatarColorPickerDialog> createState() =>
//       _AvatarColorPickerDialogState();
// }
//
// class _AvatarColorPickerDialogState extends State<AvatarColorPickerDialog> {
//   Color _color1 = Color();
//   Color _color2 = Colors.lightBlue;
//   String _username = "flutterDev";
//
//   @override
//   void initState() {
//     super.initState();
//     _setRandomName(); // Optional: start with a random name
//   }
//
//   String _generateAvatarUrl() {
//     final hex1 = _color1.value.toRadixString(16).substring(2);
//     final hex2 = _color2.value.toRadixString(16).substring(2);
//     return 'https://api.dicebear.com/7.x/adventurer/svg?seed=$_username&backgroundType=gradientLinear&backgroundColor=$hex1,$hex2';
//   }
//
//   Future<void> _setRandomName() async {
//     final faker = Faker();
//     final fullName = faker.person.name();
//     const prefixes = ['Mr.', 'Mrs.', 'Ms.', 'Dr.', 'Prof.', 'Miss'];
//     final parts = fullName.split(' ');
//     final filteredParts =
//     parts.where((part) => !prefixes.contains(part)).toList();
//     String nameX = filteredParts.isNotEmpty ? filteredParts.first : 'avatar';
//
//     // Simulated API call to check if username is available
//     bool stat = await _checkUsernameAvailability(nameX);
//
//     if (!stat) {
//       nameX = '$nameX${Random().nextInt(999999)}';
//     }
//
//     setState(() {
//       _username = nameX;
//     });
//   }
//
//   // Simulated username availability checker
//   Future<bool> _checkUsernameAvailability(String name) async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     return Random().nextBool(); // Mocked: randomly return true/false
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: const Text('Customize Your Avatar'),
//       content: SingleChildScrollView(
//         child: Column(
//           children: [
//             // Avatar Preview
//             SvgPicture.network(
//               _generateAvatarUrl(),
//               width: 120,
//               height: 120,
//               placeholderBuilder: (context) =>
//               const CircularProgressIndicator(),
//             ),
//             const SizedBox(height: 16),
//             Text('Name: $_username'),
//             TextButton.icon(
//               onPressed: _setRandomName,
//               icon: const Icon(Icons.shuffle),
//               label: const Text("Change Name"),
//             ),
//             const SizedBox(height: 16),
//             const Text('First Gradient Color'),
//             ColorPicker(
//               pickerColor: _color1,
//               onColorChanged: (color) => setState(() => _color1 = color),
//               enableAlpha: false,
//               pickerAreaHeightPercent: 0.4,
//               displayThumbColor: true,
//             ),
//             const SizedBox(height: 16),
//             const Text('Second Gradient Color'),
//             ColorPicker(
//               pickerColor: _color2,
//               onColorChanged: (color) => setState(() => _color2 = color),
//               enableAlpha: false,
//               pickerAreaHeightPercent: 0.4,
//               displayThumbColor: true,
//             ),
//           ],
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () {
//             Navigator.of(context).pop(_generateAvatarUrl());
//           },
//           child: const Text('Done'),
//         ),
//       ],
//     );
//   }
// }
