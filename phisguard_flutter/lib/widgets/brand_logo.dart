// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/phishguard_theme.dart';

/// Geometric shield emblem paired with the public "PhishGuard" wordmark.
class PhishGuardLogo extends StatelessWidget {
  const PhishGuardLogo({
    super.key,
    this.compact = false,
    this.showSubtitle = false,
  });

  final bool compact;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final markSize = compact ? 32.0 : 36.0;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: 'PhishGuard home',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: markSize,
            height: markSize,
            decoration: BoxDecoration(
              color: PhishGuardColors.primary,
              borderRadius: BorderRadius.circular(compact ? 9 : 10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1E0F5C5C),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: CustomPaint(
              painter: _ShieldMarkPainter(),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'PhishGuard',
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: compact ? 16.5 : 18.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: PhishGuardColors.navy,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (showSubtitle)
                  Text(
                    'Message safety triage · Phase 1',
                    style: textTheme.labelSmall?.copyWith(
                      color: PhishGuardColors.textMuted,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.1,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shieldPath = Path()
      ..moveTo(w * 0.50, h * 0.18)
      ..lineTo(w * 0.78, h * 0.29)
      ..lineTo(w * 0.78, h * 0.50)
      ..quadraticBezierTo(w * 0.78, h * 0.71, w * 0.50, h * 0.83)
      ..quadraticBezierTo(w * 0.22, h * 0.71, w * 0.22, h * 0.50)
      ..lineTo(w * 0.22, h * 0.29)
      ..close();

    final shieldStroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.96)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeJoin = StrokeJoin.round;

    final checkPath = Path()
      ..moveTo(w * 0.37, h * 0.50)
      ..lineTo(w * 0.46, h * 0.60)
      ..lineTo(w * 0.64, h * 0.41);

    final checkStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.072
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(shieldPath, shieldStroke);
    canvas.drawPath(checkPath, checkStroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
