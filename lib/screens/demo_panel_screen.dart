import 'package:flutter/material.dart';

import '../services/watch_controller.dart';
import '../theme/alada_wear_theme.dart';
import '../widgets/alada_wear_icons.dart';
import '../widgets/server_settings_dialog.dart';

/// Accessible via horizontal swipe right from `HomeWatchScreen`.
/// Circular scrollable dark OLED glass buttons crafted for live hackathon judging.
class DemoPanelScreen extends StatelessWidget {
  const DemoPanelScreen({super.key, required this.controller});

  final WatchController controller;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final side = size.shortestSide;
    final horizontalPad = (side * 0.115).clamp(18.0, 32.0);
    final verticalPad = (side * 0.14).clamp(24.0, 38.0);

    return Container(
      color: AladaWearColors.oledBlack,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPad,
          vertical: verticalPad,
        ),
        children: <Widget>[
          // Header with live status dot
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              StatusDotIndicator(
                isConnected: controller.isSocketConnected,
                size: 7,
              ),
              const SizedBox(width: 6),
              Text(
                'Demo dolandyryş',
                style: AladaWearTheme.labelStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AladaWearColors.mutedSlate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 1. High BP anomaly -> triggers real 20s Auto-SOS
          _DemoGlassButton(
            label: 'Dawleniýa 178/108',
            subtitle: 'Awto-SOS (20 s)',
            borderColor: AladaWearColors.coralRed,
            accentColor: AladaWearColors.glowingRedHalo,
            leading: const PulseHeartIcon(
              size: 15,
              color: AladaWearColors.coralRed,
            ),
            onTap: () => controller.pushTelemetry(
              sys: 178,
              dia: 108,
              hr: 118,
              oxygen: 93,
            ),
          ),
          const SizedBox(height: 8),

          // 2. Fall detection -> triggers 20s Auto-SOS
          _DemoGlassButton(
            label: 'Ýykylma (Fall)',
            subtitle: 'Ýykylma duýduryşy',
            borderColor: AladaWearColors.amberAlert,
            accentColor: AladaWearColors.amberAlert,
            onTap: () => controller.triggerFallDemo(),
          ),
          const SizedBox(height: 8),

          // 3. Normal vitals push
          _DemoGlassButton(
            label: 'Normal 124/82',
            subtitle: '78 BPM • SpO2 98%',
            borderColor: AladaWearColors.vitalEmerald,
            accentColor: AladaWearColors.vitalEmerald,
            onTap: () =>
                controller.pushTelemetry(sys: 124, dia: 82, hr: 78, oxygen: 98),
          ),
          const SizedBox(height: 8),

          // 4. Server IP & /api/health ping modal
          _DemoGlassButton(
            label: 'Serwer IP',
            subtitle: controller.config.baseUrl.replaceFirst('http://', ''),
            borderColor: AladaWearColors.medicalSkyBlue.withValues(alpha: 0.7),
            accentColor: AladaWearColors.medicalSkyBlue,
            onTap: () => showServerSettingsModal(
              context,
              controller: controller,
              showDemoSkip: false,
            ),
          ),
          const SizedBox(height: 8),

          // 5. Reset to Pairing screen to demo 6-digit code live
          _DemoGlassButton(
            label: 'Kody täzele',
            subtitle: '6 belgili jübütleşme',
            borderColor: AladaWearColors.glassBorder,
            accentColor: AladaWearColors.pureWhite,
            leading: const SyncArrowsIcon(
              size: 14,
              color: AladaWearColors.medicalSkyBlue,
            ),
            onTap: () => controller.resetToPairing(),
          ),
        ],
      ),
    );
  }
}

class _DemoGlassButton extends StatelessWidget {
  const _DemoGlassButton({
    required this.label,
    required this.subtitle,
    required this.borderColor,
    required this.accentColor,
    required this.onTap,
    this.leading,
  });

  final String label;
  final String subtitle;
  final Color borderColor;
  final Color accentColor;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: AladaWearTheme.glassCardDecoration(
          borderRadius: 20,
          borderColor: borderColor,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 7),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AladaWearTheme.tabularStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AladaWearColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AladaWearTheme.labelStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
