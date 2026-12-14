import 'package:flutter/material.dart';

import '../services/watch_controller.dart';
import '../theme/alada_wear_theme.dart';
import '../widgets/alada_wear_icons.dart';
import '../widgets/server_settings_dialog.dart';

/// State: `unpaired` — 6-digit pairing code screen for ALADA Wear OS.
class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key, required this.controller});

  final WatchController controller;

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final side = size.shortestSide;
    final codeFontSize = (side * 0.165).clamp(26.0, 38.0);
    final pad = AladaWearTheme.circularSafePadding(
      size,
      horizontalFactor: 0.09,
      verticalFactor: 0.085,
    );

    return Container(
      color: AladaWearColors.oledBlack,
      padding: pad,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          // Top rotating sync vector icon + subtle live socket dot
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SyncArrowsIcon(
                  size: (side * 0.145).clamp(24.0, 32.0),
                  color: AladaWearColors.medicalSkyBlue,
                  turns: _spinController,
                ),
                const SizedBox(height: 4),
                StatusDotIndicator(
                  isConnected: widget.controller.isSocketConnected,
                  size: 6,
                ),
              ],
            ),
          ),

          // Center oversized 6-digit wide-tracked code (tap to refresh)
          GestureDetector(
            onTap: widget.controller.isBusy
                ? null
                : () => widget.controller.requestPairingCode(),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.controller.formattedPairingCode,
                style: AladaWearTheme.tabularStyle(
                  fontSize: codeFontSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3.0,
                  color: AladaWearColors.pureWhite,
                ),
              ),
            ),
          ),

          // Bottom crisp ALADA wordmark (long-press for server modal) + tiny Sazla pill
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              GestureDetector(
                onLongPress: () => showServerSettingsModal(
                  context,
                  controller: widget.controller,
                  showDemoSkip: true,
                ),
                child: Text(
                  'ALADA',
                  style: AladaWearTheme.labelStyle(
                    fontSize: (side * 0.068).clamp(11.0, 15.0),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.2,
                    color: AladaWearColors.mutedSlate,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              GestureDetector(
                onTap: () => showServerSettingsModal(
                  context,
                  controller: widget.controller,
                  showDemoSkip: true,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: AladaWearTheme.glassCardDecoration(
                    borderRadius: 12,
                  ),
                  child: Text(
                    'Sazla',
                    style: AladaWearTheme.labelStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: AladaWearColors.medicalSkyBlue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
