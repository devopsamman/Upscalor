import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class VideoIllustration extends StatelessWidget {
  final double size;

  const VideoIllustration({
    super.key,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Back card
          Positioned(
            right: 0,
            top: size * 0.15,
            child: Transform.rotate(
              angle: 0.1,
              child: Container(
                width: size * 0.75,
                height: size * 0.75,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size * 0.15),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryPurple.withOpacity(0.5),
                      AppTheme.primaryViolet.withOpacity(0.5),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryViolet.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(5, 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Front card
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: size * 0.8,
              height: size * 0.8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.15),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryPurple,
                    AppTheme.primaryViolet,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryViolet.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Center(
                child: CustomPaint(
                  size: Size(size * 0.35, size * 0.35),
                  painter: PlayIconPainter(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlayIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, size.height / 2);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

