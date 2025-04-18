// Custom animated snackbar
import 'package:flutter/material.dart';

class HighScoreSnackbar extends StatefulWidget {
  final String message;
  final bool isNewRecord;
  final Duration duration;

  const HighScoreSnackbar({
    super.key,
    required this.message,
    required this.isNewRecord,
    this.duration = const Duration(seconds: 3),
  });

  @override
  _HighScoreSnackbarState createState() => _HighScoreSnackbarState();
}

class _HighScoreSnackbarState extends State<HighScoreSnackbar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: -150, end: 0).animate(_controller);
    _controller.forward();
    Future.delayed(widget.duration).then((_) => _controller.reverse());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => Positioned(
        left: 20,
        right: 20,
        bottom: _animation.value,
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isNewRecord
                  ? [Colors.amber, Colors.orange]
                  : [Colors.green, Colors.lightGreen],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 15,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.isNewRecord
                    ? Icons.wind_power
                    : Icons.check_circle,
                color: Colors.white,
                size: 24,
              ),
              SizedBox(width: 16),
              Flexible(
                child: Text(
                  widget.message,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

//                Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     _buildDialogButton(
//                       context,
//                       label: 'Play Again',
//                       icon: Icons.refresh,
//                       onPressed: () {
//                         controller.resetGame();
//                         Navigator.pop(context);
//                       },
//                     ),
//                     _buildDialogButton(
//                       context,
//                       label: 'Main Menu',
//                       icon: Icons.home,
//                       onPressed: () {
//                         controller.resetGame();
//                         Navigator.popUntil(context, (route) => route.isFirst);
//                       },
//                     ),
//                   ],
//                 ),


// Widget _buildDialogButton(
//     BuildContext context, {
//       required String label,
//       required IconData icon,
//       required VoidCallback onPressed,
//     }) {
//   return ElevatedButton.icon(
//     icon: Icon(icon, size: 24,color: Colors.white,),
//     label: Text(label),
//     style: ElevatedButton.styleFrom(
//
//       backgroundColor: AppTheme.accentColor,
//       iconColor: Colors.white,
//       foregroundColor: Colors.white,
//       textStyle: TextStyle(color: Colors.white),
//       padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//       elevation: 8,
//       shadowColor: Colors.black38,
//     ),
//     onPressed: onPressed,
//   );
// }