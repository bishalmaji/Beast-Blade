import 'package:flutter/material.dart';

class LoadingBubbles extends StatefulWidget {
  final Color color;
  final double size;

  const LoadingBubbles({
    super.key,
    this.color = Colors.white,
    this.size = 30,
  });

  @override
  _LoadingBubblesState createState() => _LoadingBubblesState();
}

class _LoadingBubblesState extends State<LoadingBubbles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final animation = Tween(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _controller,
                curve: Interval(
                  0.2 * index,
                  0.2 * (index + 1),
                  curve: Curves.easeInOut,
                ),
              ),
            );

            return Transform.translate(
              offset: Offset(0, animation.value * -15),
              child: Opacity(
                opacity: 1 - animation.value,
                child: Container(
                  width: widget.size * 0.3,
                  height: widget.size * 0.3,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}