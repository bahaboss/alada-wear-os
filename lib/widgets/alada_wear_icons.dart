import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/alada_wear_theme.dart';

/// Bespoke CustomPainter vector icons for ALADA Wear OS.
/// Strictly zero Material Icons, zero Cupertino icons, zero emojis.

class SatelliteGpsIcon extends StatelessWidget {
  const SatelliteGpsIcon({
    super.key,
    this.size = 16,
    this.color = AladaWearColors.vitalEmerald,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SatelliteGpsPainter(color: color)),
    );
  }
}

class _SatelliteGpsPainter extends CustomPainter {
  const _SatelliteGpsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.105
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Rotated satellite body + solar panels at -45 deg
    canvas.save();
    canvas.translate(s * 0.44, s * 0.44);
    canvas.rotate(-math.pi / 4);

    // Central core
    final coreRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.24, height: s * 0.24),
      Radius.circular(s * 0.05),
    );
    canvas.drawRRect(coreRect, fillPaint);

    // Left solar wing
    final leftWing = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(-s * 0.27, 0),
        width: s * 0.20,
        height: s * 0.15,
      ),
      Radius.circular(s * 0.03),
    );
    canvas.drawRRect(leftWing, strokePaint);

    // Right solar wing
    final rightWing = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(s * 0.27, 0),
        width: s * 0.20,
        height: s * 0.15,
      ),
      Radius.circular(s * 0.03),
    );
    canvas.drawRRect(rightWing, strokePaint);

    canvas.restore();

    // Signal arcs bottom-right
    final arcCenter = Offset(s * 0.56, s * 0.56);
    final innerRect = Rect.fromCircle(center: arcCenter, radius: s * 0.21);
    final outerRect = Rect.fromCircle(center: arcCenter, radius: s * 0.36);

    canvas.drawArc(innerRect, 0.12, math.pi * 0.42, false, strokePaint);
    canvas.drawArc(outerRect, 0.08, math.pi * 0.45, false, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SatelliteGpsPainter oldDelegate) =>
      oldDelegate.color != color;
}

class MinimalAmbulanceIcon extends StatelessWidget {
  const MinimalAmbulanceIcon({
    super.key,
    this.size = 20,
    this.color = AladaWearColors.medicalSkyBlue,
    this.crossColor = AladaWearColors.oledBlack,
  });

  final double size;
  final Color color;
  final Color crossColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.25,
      height: size,
      child: CustomPaint(
        painter: _MinimalAmbulancePainter(color: color, crossColor: crossColor),
      ),
    );
  }
}

class _MinimalAmbulancePainter extends CustomPainter {
  const _MinimalAmbulancePainter({
    required this.color,
    required this.crossColor,
  });

  final Color color;
  final Color crossColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final darkPaint = Paint()
      ..color = crossColor
      ..style = PaintingStyle.fill;

    // Beacon light on roof
    final beacon = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.40, h * 0.05, w * 0.14, h * 0.11),
      Radius.circular(h * 0.05),
    );
    canvas.drawRRect(beacon, bodyPaint);

    // Main ambulance box (left)
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.05, h * 0.18, w * 0.58, h * 0.56),
      Radius.circular(h * 0.12),
    );
    canvas.drawRRect(box, bodyPaint);

    // Front cabin (right)
    final cabPath = Path()
      ..moveTo(w * 0.61, h * 0.27)
      ..lineTo(w * 0.78, h * 0.27)
      ..quadraticBezierTo(w * 0.85, h * 0.27, w * 0.88, h * 0.36)
      ..lineTo(w * 0.94, h * 0.52)
      ..quadraticBezierTo(w * 0.96, h * 0.58, w * 0.96, h * 0.64)
      ..lineTo(w * 0.96, h * 0.68)
      ..quadraticBezierTo(w * 0.96, h * 0.74, w * 0.89, h * 0.74)
      ..lineTo(w * 0.61, h * 0.74)
      ..close();
    canvas.drawPath(cabPath, bodyPaint);

    // Windshield cutout
    final windowPath = Path()
      ..moveTo(w * 0.68, h * 0.34)
      ..lineTo(w * 0.78, h * 0.34)
      ..lineTo(w * 0.85, h * 0.50)
      ..lineTo(w * 0.68, h * 0.50)
      ..close();
    canvas.drawPath(windowPath, darkPaint);

    // Dark medical cross centered on main box
    final crossCx = w * 0.34;
    final crossCy = h * 0.46;
    final crossArm = h * 0.26;
    final crossThick = h * 0.095;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(crossCx, crossCy),
          width: crossArm,
          height: crossThick,
        ),
        Radius.circular(h * 0.02),
      ),
      darkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(crossCx, crossCy),
          width: crossThick,
          height: crossArm,
        ),
        Radius.circular(h * 0.02),
      ),
      darkPaint,
    );

    // Wheel wells (dark cutout) + wheels (colored rim with dark hub)
    final leftWheel = Offset(w * 0.26, h * 0.76);
    final rightWheel = Offset(w * 0.76, h * 0.76);
    final outerR = h * 0.17;
    final rimR = h * 0.13;
    final hubR = h * 0.055;

    for (final wheel in <Offset>[leftWheel, rightWheel]) {
      canvas.drawCircle(wheel, outerR, darkPaint);
      canvas.drawCircle(wheel, rimR, bodyPaint);
      canvas.drawCircle(wheel, hubR, darkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MinimalAmbulancePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.crossColor != crossColor;
}

class SyncArrowsIcon extends StatelessWidget {
  const SyncArrowsIcon({
    super.key,
    this.size = 28,
    this.color = AladaWearColors.medicalSkyBlue,
    this.turns,
  });

  final double size;
  final Color color;
  final Animation<double>? turns;

  @override
  Widget build(BuildContext context) {
    final child = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SyncArrowsPainter(color: color)),
    );

    if (turns != null) {
      return RotationTransition(turns: turns!, child: child);
    }
    return child;
  }
}

class _SyncArrowsPainter extends CustomPainter {
  const _SyncArrowsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    final radius = s * 0.34;
    final strokeW = s * 0.095;

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Top-right arc
    canvas.drawArc(rect, -math.pi * 0.78, math.pi * 0.72, false, arcPaint);
    // Bottom-left arc
    canvas.drawArc(rect, math.pi * 0.22, math.pi * 0.72, false, arcPaint);

    final headPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Arrowhead 1 (near angle -0.06 * pi)
    _drawArrowHead(
      canvas,
      center: center,
      radius: radius,
      angle: -math.pi * 0.06,
      size: s * 0.16,
      paint: headPaint,
    );

    // Arrowhead 2 (near angle 0.94 * pi)
    _drawArrowHead(
      canvas,
      center: center,
      radius: radius,
      angle: math.pi * 0.94,
      size: s * 0.16,
      paint: headPaint,
    );
  }

  void _drawArrowHead(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double angle,
    required double size,
    required Paint paint,
  }) {
    final tip = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    // Tangent direction for clockwise sweep
    final tangent = angle + math.pi / 2;
    final wing1 = Offset(
      tip.dx - size * math.cos(tangent - 0.55),
      tip.dy - size * math.sin(tangent - 0.55),
    );
    final wing2 = Offset(
      tip.dx - size * math.cos(tangent + 0.55),
      tip.dy - size * math.sin(tangent + 0.55),
    );

    final path = Path()
      ..moveTo(wing1.dx, wing1.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(wing2.dx, wing2.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SyncArrowsPainter oldDelegate) =>
      oldDelegate.color != color;
}

class PulseHeartIcon extends StatelessWidget {
  const PulseHeartIcon({
    super.key,
    this.size = 16,
    this.color = AladaWearColors.coralRed,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PulseHeartPainter(color: color)),
    );
  }
}

class _PulseHeartPainter extends CustomPainter {
  const _PulseHeartPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final heartPath = Path()
      ..moveTo(w * 0.50, h * 0.86)
      ..cubicTo(w * 0.14, h * 0.62, w * 0.06, h * 0.34, w * 0.24, h * 0.20)
      ..cubicTo(w * 0.35, h * 0.12, w * 0.46, h * 0.18, w * 0.50, h * 0.29)
      ..cubicTo(w * 0.54, h * 0.18, w * 0.65, h * 0.12, w * 0.76, h * 0.20)
      ..cubicTo(w * 0.94, h * 0.34, w * 0.86, h * 0.62, w * 0.50, h * 0.86)
      ..close();

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(heartPath, fillPaint);

    // Subtle dark ECG pulse line across heart
    final pulsePaint = Paint()
      ..color = AladaWearColors.oledBlack
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pulse = Path()
      ..moveTo(w * 0.22, h * 0.49)
      ..lineTo(w * 0.38, h * 0.49)
      ..lineTo(w * 0.44, h * 0.34)
      ..lineTo(w * 0.53, h * 0.60)
      ..lineTo(w * 0.60, h * 0.49)
      ..lineTo(w * 0.78, h * 0.49);
    canvas.drawPath(pulse, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant _PulseHeartPainter oldDelegate) =>
      oldDelegate.color != color;
}

class StatusDotIndicator extends StatelessWidget {
  const StatusDotIndicator({
    super.key,
    required this.isConnected,
    this.size = 8,
  });

  final bool isConnected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StatusDotPainter(
          color: isConnected
              ? AladaWearColors.vitalEmerald
              : AladaWearColors.amberAlert,
          glow: isConnected,
        ),
      ),
    );
  }
}

class _StatusDotPainter extends CustomPainter {
  const _StatusDotPainter({required this.color, required this.glow});

  final Color color;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.36;

    if (glow) {
      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.48)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
      canvas.drawCircle(center, radius * 1.45, glowPaint);
    }

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _StatusDotPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.glow != glow;
}
