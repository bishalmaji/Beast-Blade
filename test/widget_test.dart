import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: NeonBackground(),
      ),
    );
  }
}

class NeonBackground extends StatefulWidget {
  @override
  _NeonBackgroundState createState() => _NeonBackgroundState();
}

class _NeonBackgroundState extends State<NeonBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Random random;

  @override
  void initState() {
    super.initState();
    random = Random();
    _controller = AnimationController(vsync: this, duration: Duration(seconds: 10));
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Dark background
        Container(
          color: Colors.black,
        ),
        // Custom animated neon lines
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Stack(
              children: [
                // First set of neon lines with random movement
                _createNeonLine(
                  color: Colors.blue,
                  startX: 100 + 200 * _animation.value,
                  startY: 100 + 100 * _animation.value,
                  endX: 300 + 200 * (1 - _animation.value),
                  endY: 300 + 100 * (1 - _animation.value),
                ),
                // Second set of neon lines with random movement
                _createNeonLine(
                  color: Colors.red,
                  startX: 50 + 200 * (1 - _animation.value),
                  startY: 200 + 100 * _animation.value,
                  endX: 350 + 200 * _animation.value,
                  endY: 400 + 100 * (1 - _animation.value),
                ),
                // Third set of neon lines with random movement
                _createNeonLine(
                  color: Colors.green,
                  startX: 150 + 200 * _animation.value,
                  startY: 150 + 100 * (1 - _animation.value),
                  endX: 450 + 200 * (1 - _animation.value),
                  endY: 250 + 100 * _animation.value,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _createNeonLine({required Color color, required double startX, required double startY, required double endX, required double endY}) {
    return Positioned(
      top: startY,
      left: startX,
      child: Container(
        width: endX - startX,
        height: endY - startY,
        child: CustomPaint(
          painter: NeonLinePainter(
            color: color,
            gradientColor: color.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}

class NeonLinePainter extends CustomPainter {
  final Color color;
  final Color gradientColor;

  NeonLinePainter({required this.color, required this.gradientColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final gradient = LinearGradient(
      colors: [color, gradientColor],
      stops: [0.0, 1.0],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final shader = gradient.createShader(Offset.zero & size);
    paint.shader = shader;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, size.height);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}