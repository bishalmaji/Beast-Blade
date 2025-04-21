// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';
//
//
// class WorkScreen extends StatefulWidget {
//   @override
//   _WorkScreenState createState() => _WorkScreenState();
// }
//
// class _WorkScreenState extends State<WorkScreen> with TickerProviderStateMixin {
//   late AnimationController _textController;
//   late Animation<int> _countdownAnimation;
//   String _countdownText = "3";
//   bool _showAnimations = true;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _textController = AnimationController(
//       vsync: this,
//       duration: Duration(milliseconds: 2800),
//     );
//
//     _countdownAnimation = StepTween(begin: 2, end: 0).animate(_textController)
//       ..addListener(() {
//         setState(() {
//           _countdownText = _countdownAnimation.value > 0
//               ? _countdownAnimation.value.toString()
//               : "GO!";
//         });
//       });
//
//     _textController.forward();
//
//     Future.delayed(Duration(milliseconds: 4000), () {
//       setState(() => _showAnimations = false);
//     });
//   }
//
//   @override
//   void dispose() {
//     _textController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Center(
//         child: _showAnimations
//             ? Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Stack(
//               children: [
//                 // Devil animation
//                 SizedBox(
//                   width: 400,
//                   height: 400,
//                   child: Lottie.asset(
//                     'assets/anim/devil.json',
//                     fit: BoxFit.cover,
//                     repeat: false,
//                   ),
//                 ),
//                 // Box blast with animated text
//                 Positioned(
//                   right: 10,
//                   bottom: 75,
//                   child: Stack(
//                     children: [
//                       SizedBox(
//                         width: 160,
//                         height: 160,
//                         child: Lottie.asset(
//                           'assets/anim/boxblast.json',
//                           fit: BoxFit.cover,
//                           repeat: false,
//                         ),
//                       ),
//                       Positioned.fill(
//                         child: Center(
//                           child: AnimatedSwitcher(
//                             duration: Duration(milliseconds: 300),
//                             transitionBuilder: (child, animation) =>
//                                 ScaleTransition(
//                                   scale: animation,
//                                   child: FadeTransition(
//                                     opacity: animation,
//                                     child: child,
//                                   ),
//                                 ),
//                             child: Text(
//                               _countdownText,
//                               key: ValueKey(_countdownText),
//                               style: TextStyle(
//                                 fontSize: _countdownText == "GO!" ? 42 : 28,
//                                 fontWeight: FontWeight.w900,
//                                 letterSpacing: 1.5,
//                                 color: Colors.yellow[700],
//                                 shadows: [
//                                   Shadow(
//                                     color: Colors.black,
//                                     blurRadius: 10,
//                                     offset: Offset(0, 0),
//                                   ),
//                                   Shadow(
//                                     color: Colors.orange.withOpacity(0.7),
//                                     blurRadius: 20,
//                                     offset: Offset(0, 0),
//                                   ),
//                                   Shadow(
//                                     color: Colors.yellow.withOpacity(0.4),
//                                     blurRadius: 30,
//                                     offset: Offset(0, 0),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         )
//             : SizedBox.shrink(),
//       ),
//     );
//   }
// }
//
//
//
// child: AnimatedBackground(
// behaviour: RacingLinesBehaviour(
// direction: LineDirection.Ttb,
// numLines: 15,
// // speed: Duration(milliseconds: 4000),
// // lineLength: 20,
// ),
//
