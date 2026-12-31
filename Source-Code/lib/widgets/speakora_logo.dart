import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_theme.dart';

class SpeakoraLogo extends StatelessWidget {
  const SpeakoraLogo({
    super.key,
    this.size = 40,
    this.showWordmark = true,
    this.invert = false,
  });

  final double size;
  final bool showWordmark;
  final bool invert;

  @override
  Widget build(BuildContext context) {
    final textColor =
        invert ? Colors.white : Theme.of(context).colorScheme.onSurface;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.30),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.indigo,
                AppColors.violet,
                AppColors.coral,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.indigo.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _SpeakoraMarkPainter(),
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 11),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: TextStyle(
                  fontSize: size * 0.44,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                  height: 1.0,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'VOICE & PHONETICS',
                style: TextStyle(
                  fontSize: size * 0.21,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                  color: invert
                      ? Colors.white70
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SpeakoraMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.10;

    final w = size.width;
    final h = size.height;
    final centerY = h * 0.50;

    // Five rhythmic sound-wave bars representing clear speech cadence.
    const heights = <double>[0.22, 0.44, 0.62, 0.38, 0.20];
    const xPositions = <double>[0.24, 0.37, 0.50, 0.63, 0.76];

    for (var i = 0; i < heights.length; i++) {
      final half = (h * heights[i]) / 2;
      final x = w * xPositions[i];
      canvas.drawLine(
        Offset(x, centerY - half),
        Offset(x, centerY + half),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
