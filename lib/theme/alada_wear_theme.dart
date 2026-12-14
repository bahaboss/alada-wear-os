import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Battery-safe circular OLED design tokens for ALADA Wear OS.
class AladaWearColors {
  static const Color oledBlack = Color(0xFF000000);
  static const Color deepCanvas = Color(0xFF0B1120);
  static const Color glassFill = Color(0x14FFFFFF);
  static const Color glassBorder = Color(0x28FFFFFF);
  static const Color glassFillStrong = Color(0x1FFFFFFF);

  static const Color coralRed = Color(0xFFE11D48);
  static const Color glowingRedHalo = Color(0xFFFF2E4D);
  static const Color medicalSkyBlue = Color(0xFF38BDF8);
  static const Color vitalEmerald = Color(0xFF059669);
  static const Color amberAlert = Color(0xFFF59E0B);

  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color mutedSlate = Color(0xFF94A3B8);
  static const Color dimAmbient = Color(0xFF64748B);
}

class AladaWearTheme {
  static ThemeData build() {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AladaWearColors.oledBlack,
      colorScheme: const ColorScheme.dark(
        surface: AladaWearColors.oledBlack,
        primary: AladaWearColors.coralRed,
        secondary: AladaWearColors.medicalSkyBlue,
        tertiary: AladaWearColors.vitalEmerald,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: AladaWearColors.pureWhite,
        displayColor: AladaWearColors.pureWhite,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }

  static TextStyle tabularStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AladaWearColors.pureWhite,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  static TextStyle labelStyle({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AladaWearColors.pureWhite,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Calculates bezel-safe symmetric padding for circular 384x384 and 454x454 OLED screens.
  static EdgeInsets circularSafePadding(
    Size screenSize, {
    double horizontalFactor = 0.085,
    double verticalFactor = 0.075,
  }) {
    final side = math.min(screenSize.width, screenSize.height);
    return EdgeInsets.symmetric(
      horizontal: (side * horizontalFactor).clamp(14.0, 28.0),
      vertical: (side * verticalFactor).clamp(12.0, 26.0),
    );
  }

  static BoxDecoration glassCardDecoration({
    double borderRadius = 18,
    Color? borderColor,
    Color? fillColor,
  }) {
    return BoxDecoration(
      color: fillColor ?? AladaWearColors.glassFill,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor ?? AladaWearColors.glassBorder,
        width: 1.0,
      ),
    );
  }
}

/// Full-bleed glowing outer bezel circular progress arc painter.
class BezelArcPainter extends CustomPainter {
  const BezelArcPainter({
    required this.progress,
    required this.color,
    this.glowColor,
    this.strokeWidth = 6.0,
    this.trackColor = const Color(0x1EFFFFFF),
  });

  final double progress;
  final Color color;
  final Color? glowColor;
  final double strokeWidth;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - strokeWidth - 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped <= 0.0) return;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * clamped;

    final glowPaint = Paint()
      ..color = (glowColor ?? color).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant BezelArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
