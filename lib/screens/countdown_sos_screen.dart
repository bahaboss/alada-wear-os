import 'package:flutter/material.dart';

import '../services/watch_controller.dart';
import '../theme/alada_wear_theme.dart';

/// State: `sosCountdown` — 20s Auto-SOS bezel countdown with emerald cancel pill.
class CountdownSosScreen extends StatelessWidget {
  const CountdownSosScreen({super.key, required this.controller});

  final WatchController controller;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final side = size.shortestSide;
    final telemetry = controller.latestTelemetry;
    final pad = AladaWearTheme.circularSafePadding(
      size,
      horizontalFactor: 0.11,
      verticalFactor: 0.105,
    );

    return Container(
      color: AladaWearColors.oledBlack,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Full-bleed glowing coral-red outer bezel countdown arc
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: controller.countdownProgress),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOut,
            builder: (context, animatedProgress, _) {
              return CustomPaint(
                painter: BezelArcPainter(
                  progress: animatedProgress,
                  color: AladaWearColors.coralRed,
                  glowColor: AladaWearColors.glowingRedHalo,
                  strokeWidth: (side * 0.028).clamp(5.0, 7.0),
                ),
              );
            },
          ),

          // Foreground bezel-safe content
          Padding(
            padding: pad,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                // Top telemetry readout ("178/108" white/coral split) + short reason
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    RichText(
                      text: TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: '${telemetry.systolicBp}',
                            style: AladaWearTheme.tabularStyle(
                              fontSize: (side * 0.088).clamp(15.0, 20.0),
                              fontWeight: FontWeight.w800,
                              color: AladaWearColors.pureWhite,
                            ),
                          ),
                          TextSpan(
                            text: '/',
                            style: AladaWearTheme.tabularStyle(
                              fontSize: (side * 0.082).clamp(14.0, 18.0),
                              fontWeight: FontWeight.w700,
                              color: AladaWearColors.mutedSlate,
                            ),
                          ),
                          TextSpan(
                            text: '${telemetry.diastolicBp}',
                            style: AladaWearTheme.tabularStyle(
                              fontSize: (side * 0.088).clamp(15.0, 20.0),
                              fontWeight: FontWeight.w800,
                              color: AladaWearColors.glowingRedHalo,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      controller.sosReasonTk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AladaWearTheme.labelStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AladaWearColors.coralRed,
                      ),
                    ),
                  ],
                ),

                // Center oversized bold white countdown ("18 s")
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        '${controller.countdownSeconds}',
                        style: AladaWearTheme.tabularStyle(
                          fontSize: (side * 0.24).clamp(38.0, 54.0),
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          color: AladaWearColors.pureWhite,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        's',
                        style: AladaWearTheme.labelStyle(
                          fontSize: (side * 0.11).clamp(18.0, 24.0),
                          fontWeight: FontWeight.w700,
                          color: AladaWearColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom curved bright emerald cancel pill button
                GestureDetector(
                  onTap: () => controller.cancelSos(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AladaWearColors.vitalEmerald,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AladaWearColors.vitalEmerald.withValues(
                            alpha: 0.42,
                          ),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Text(
                      'Ýatyrmak',
                      style: AladaWearTheme.labelStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AladaWearColors.pureWhite,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
