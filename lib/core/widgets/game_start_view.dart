import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class GameStartView extends StatefulWidget {
  @override
  _GameStartViewState createState() => _GameStartViewState();
}

class _GameStartViewState extends State<GameStartView> with TickerProviderStateMixin {
  late AnimationController _textController;
  late Animation<int> _countdownAnimation;
  String _countdownText = "3";
  bool _showAnimations = true;

  @override
  void initState() {
    super.initState();
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _countdownAnimation = StepTween(begin: 3, end: 0).animate(_textController)
      ..addListener(() {
        setState(() {
          _countdownText = _countdownAnimation.value > 0
              ? _countdownAnimation.value.toString()
              : "GO!";
        });
      });

    _textController.forward();
    Future.delayed(const Duration(seconds: 4), () {
      setState(() => _showAnimations = false);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: _showAnimations
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                SizedBox(
                  width: 400,
                  height: 400,
                  child: Lottie.asset(
                    'assets/anim/devil.json',
                    fit: BoxFit.cover,
                    repeat: false,
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 75,
                  child: Stack(
                    children: [
                      SizedBox(
                        width: 160,
                        height: 160,
                        child: Lottie.asset(
                          'assets/anim/boxblast.json',
                          fit: BoxFit.cover,
                          repeat: false,
                        ),
                      ),
                      Positioned.fill(
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _countdownText,
                              key: ValueKey(_countdownText),
                              style: TextStyle(
                                fontSize: _countdownText == "GO!" ? 42 : 28,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                color: Colors.yellow[700],
                                shadows: [
                                  Shadow(
                                    color: Colors.black,
                                    blurRadius: 10,
                                    offset: Offset.zero,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        )
            : const SizedBox.shrink(),
      ),
    );
  }
}