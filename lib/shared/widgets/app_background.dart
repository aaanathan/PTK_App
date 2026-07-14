import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class AppBackground extends StatefulWidget {
  final Widget child;

  const AppBackground({required this.child, super.key});

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // A slow, premium animation that takes 60 seconds to loop
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Slow circular animation trajectory for shifting the blurred gradient
        final double angle = _controller.value * 2 * pi;
        final double dx = 25 * cos(angle);
        final double dy = 25 * sin(angle);

        return Stack(
          children: [
            // 1. Blurred, moving abstract gradient background image
            Positioned(
              // Position with bleed margin to avoid black borders during animation translations
              left: -50 + dx,
              right: -50 - dx,
              top: -50 + dy,
              bottom: -50 - dy,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 45.0, sigmaY: 45.0),
                child: Image.asset(
                  'assets/splash/abstract_bg.jpg',
                  fit: BoxFit.cover,
                  // Apply white wash in light mode, and black wash in dark mode to keep text highly readable
                  color: isDark 
                      ? Colors.black.withValues(alpha: 0.55) 
                      : Colors.white.withValues(alpha: 0.75),
                  colorBlendMode: BlendMode.srcOver,
                ),
              ),
            ),

            // 2. Moving icon pattern overlay
            Positioned.fill(
              child: CustomPaint(
                painter: IconPatternPainter(
                  brightness: Theme.of(context).brightness,
                  animationValue: _controller.value,
                ),
              ),
            ),

            // 3. Page layout child content
            if (child != null) Positioned.fill(child: child),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class IconPatternPainter extends CustomPainter {
  final Brightness brightness;
  final double animationValue;

  IconPatternPainter({
    required this.brightness,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final isDark = brightness == Brightness.dark;

    // Define pattern icons
    final icons = [
      Icons.picture_as_pdf_rounded,
      Icons.image_rounded,
      Icons.audiotrack_rounded,
      Icons.video_file_rounded,
    ];

    // Icon paint styling (extremely light and transparent for clean subtlety)
    final iconColor = (isDark ? Colors.white : const Color(0xFF0F172A))
        .withValues(alpha: isDark ? 0.025 : 0.035);

    final textStyle = TextStyle(
      color: iconColor,
      fontSize: 32,
      fontFamily: 'MaterialIcons',
    );

    // Repeating grid pattern configuration
    const double spacing = 110.0;

    // Shift pattern based on animationValue. Shifting by (spacing * icons.length)
    // guarantees that when the animation wraps from 1.0 to 0.0, the icon patterns
    // align perfectly, producing a 100% seamless, infinite animation with zero jumping.
    final double shift = animationValue * spacing * icons.length;

    canvas.save();
    // Rotate canvas slightly for a dynamic diagonal pattern
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.25); // ~14 degrees tilt
    canvas.translate(-size.width * 0.9, -size.height * 0.9);

    final cols = (size.width * 1.8 / spacing).ceil();
    final rows = (size.height * 1.8 / spacing).ceil();

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final iconIndex = (r + c) % icons.length;
        final iconData = icons[iconIndex];

        final textPainter = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: String.fromCharCode(iconData.codePoint),
            style: textStyle,
          ),
        );
        textPainter.layout();

        // Stagger columns for organic flow
        final xOffset = (r % 2 == 0) ? spacing / 2 : 0.0;
        
        // Add animated shift to move icons slowly
        final x = c * spacing + xOffset + shift;
        final y = r * spacing + shift;

        textPainter.paint(canvas, Offset(x, y));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant IconPatternPainter oldDelegate) {
    return oldDelegate.brightness != brightness ||
        oldDelegate.animationValue != animationValue;
  }
}
