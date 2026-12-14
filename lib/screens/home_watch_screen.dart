import 'package:flutter/material.dart';

import '../services/watch_controller.dart';
import '../theme/alada_wear_theme.dart';
import '../widgets/alada_wear_icons.dart';

/// State: `idleHome` — Circular OLED Watch Home with breathing SOS button & vital bento cards.
class HomeWatchScreen extends StatefulWidget {
  const HomeWatchScreen({super.key, required this.controller});

  final WatchController controller;

  @override
  State<HomeWatchScreen> createState() => _HomeWatchScreenState();
}

class _HomeWatchScreenState extends State<HomeWatchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathController;
  late final Animation<double> _glowScale;
  late final Animation<double> _glowOpacity;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _glowScale = Tween<double>(begin: 1.0, end: 1.13).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
    _glowOpacity = Tween<double>(begin: 0.34, end: 0.68).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final side = size.shortestSide;
    final sosDiameter = (side * 0.44).clamp(84.0, 96.0);
    final telemetry = widget.controller.latestTelemetry;
    final pad = AladaWearTheme.circularSafePadding(
      size,
      horizontalFactor: 0.085,
      verticalFactor: 0.072,
    );

    return Container(
      color: AladaWearColors.oledBlack,
      padding: pad,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          // Top bezel-safe GPS & live connection row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SatelliteGpsIcon(
                size: 14,
                color: AladaWearColors.vitalEmerald,
              ),
              const SizedBox(width: 4),
              Text(
                'GPS',
                style: AladaWearTheme.labelStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: AladaWearColors.vitalEmerald,
                ),
              ),
              const SizedBox(width: 6),
              StatusDotIndicator(
                isConnected: widget.controller.isSocketConnected,
                size: 6,
              ),
            ],
          ),

          // Center hero breathing coral-red circular SOS button
          GestureDetector(
            onTap: () => widget.controller.triggerImmediateSos(),
            child: AnimatedBuilder(
              animation: _breathController,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Transform.scale(
                      scale: _glowScale.value,
                      child: Container(
                        width: sosDiameter + 16,
                        height: sosDiameter + 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: <Color>[
                              AladaWearColors.glowingRedHalo.withValues(
                                alpha: _glowOpacity.value,
                              ),
                              AladaWearColors.coralRed.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    child!,
                  ],
                );
              },
              child: Container(
                width: sosDiameter,
                height: sosDiameter,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-0.25, -0.30),
                    radius: 0.95,
                    colors: <Color>[
                      AladaWearColors.glowingRedHalo,
                      AladaWearColors.coralRed,
                    ],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AladaWearColors.glowingRedHalo.withValues(
                        alpha: 0.48,
                      ),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  'SOS',
                  style: AladaWearTheme.labelStyle(
                    fontSize: (sosDiameter * 0.30).clamp(22.0, 28.0),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: AladaWearColors.pureWhite,
                  ),
                ),
              ),
            ),
          ),

          // Bottom split curved dark-glass bento cards (BP | HR)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: side * 0.045),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 6,
                    ),
                    decoration: AladaWearTheme.glassCardDecoration(
                      borderRadius: 18,
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        telemetry.formattedBp,
                        style: AladaWearTheme.tabularStyle(
                          fontSize: (side * 0.082).clamp(14.0, 18.0),
                          fontWeight: FontWeight.w800,
                          color: AladaWearColors.pureWhite,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 6,
                    ),
                    decoration: AladaWearTheme.glassCardDecoration(
                      borderRadius: 18,
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            '${telemetry.heartRate}',
                            style: AladaWearTheme.tabularStyle(
                              fontSize: (side * 0.082).clamp(14.0, 18.0),
                              fontWeight: FontWeight.w800,
                              color: AladaWearColors.pureWhite,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'BPM',
                            style: AladaWearTheme.labelStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: AladaWearColors.mutedSlate,
                            ),
                          ),
                        ],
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
