import 'package:flutter/material.dart';

import '../services/watch_controller.dart';
import '../theme/alada_wear_theme.dart';
import '../widgets/alada_wear_icons.dart';

/// State: `rescueActive` — Live ambulance brigade ETA & outer sky-blue progress arc.
class RescueEtaScreen extends StatelessWidget {
  const RescueEtaScreen({super.key, required this.controller});

  final WatchController controller;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final side = size.shortestSide;
    final isArrived =
        controller.etaMinutes <= 0 || controller.rescueStatusText == 'Ýetdi';
    final accentColor = isArrived
        ? AladaWearColors.vitalEmerald
        : AladaWearColors.medicalSkyBlue;

    final pad = AladaWearTheme.circularSafePadding(
      size,
      horizontalFactor: 0.11,
      verticalFactor: 0.11,
    );

    return Container(
      color: AladaWearColors.oledBlack,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Glowing sky-blue (or emerald on arrival) outer bezel progress arc
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: controller.rescueProgress),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            builder: (context, animatedProgress, _) {
              return CustomPaint(
                painter: BezelArcPainter(
                  progress: animatedProgress,
                  color: accentColor,
                  glowColor: accentColor,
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
                // Top row: MinimalAmbulanceIcon + brigade code ("B-03")
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    MinimalAmbulanceIcon(
                      size: (side * 0.088).clamp(16.0, 22.0),
                      color: accentColor,
                      crossColor: AladaWearColors.oledBlack,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      controller.brigadeCode,
                      style: AladaWearTheme.tabularStyle(
                        fontSize: (side * 0.082).clamp(14.0, 18.0),
                        fontWeight: FontWeight.w700,
                        color: AladaWearColors.pureWhite,
                      ),
                    ),
                  ],
                ),

                // Center oversized bold white ETA ("4 min")
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        '${controller.etaMinutes}',
                        style: AladaWearTheme.tabularStyle(
                          fontSize: (side * 0.24).clamp(38.0, 54.0),
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          color: AladaWearColors.pureWhite,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'min',
                        style: AladaWearTheme.labelStyle(
                          fontSize: (side * 0.105).clamp(16.0, 22.0),
                          fontWeight: FontWeight.w700,
                          color: AladaWearColors.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom sky-blue status label ("Ýolda" / "Ýetdi"); long-press resets demo
                GestureDetector(
                  onLongPress: controller.resetAfterRescue,
                  onTap: isArrived ? controller.resetAfterRescue : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        controller.rescueStatusText,
                        style: AladaWearTheme.labelStyle(
                          fontSize: (side * 0.088).clamp(15.0, 19.0),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isArrived ? 'Yza gaýt' : 'Basyp saklaň: yza',
                        style: AladaWearTheme.labelStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w500,
                          color: AladaWearColors.dimAmbient,
                        ),
                      ),
                    ],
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
