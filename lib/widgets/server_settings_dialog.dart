import 'package:flutter/material.dart';

import '../config/server_config.dart';
import '../models/contract_models.dart';
import '../services/watch_controller.dart';
import '../theme/alada_wear_theme.dart';
import 'alada_wear_icons.dart';

/// Opens a circular bezel-safe OLED modal to configure backend IP, ping /api/health,
/// or jump directly into Demo Home.
Future<void> showServerSettingsModal(
  BuildContext context, {
  required WatchController controller,
  bool showDemoSkip = false,
}) async {
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0xE6000000),
    builder: (dialogContext) => _ServerSettingsDialog(
      controller: controller,
      showDemoSkip: showDemoSkip,
    ),
  );
}

class _ServerSettingsDialog extends StatefulWidget {
  const _ServerSettingsDialog({
    required this.controller,
    required this.showDemoSkip,
  });

  final WatchController controller;
  final bool showDemoSkip;

  @override
  State<_ServerSettingsDialog> createState() => _ServerSettingsDialogState();
}

class _ServerSettingsDialogState extends State<_ServerSettingsDialog> {
  late final TextEditingController _urlController;
  HealthPingResult? _pingResult;
  bool _isPinging = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: widget.controller.config.baseUrl,
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _saveAndClose() async {
    setState(() => _isSaving = true);
    await widget.controller.updateServerUrl(_urlController.text);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _pingServer() async {
    setState(() {
      _isPinging = true;
      _pingResult = null;
    });
    await widget.controller.updateServerUrl(_urlController.text);
    final result = await widget.controller.pingHealth();
    if (!mounted) return;
    setState(() {
      _isPinging = false;
      _pingResult = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final safePad = AladaWearTheme.circularSafePadding(
      size,
      horizontalFactor: 0.11,
      verticalFactor: 0.12,
    );

    return Dialog.fullscreen(
      backgroundColor: AladaWearColors.oledBlack,
      child: SingleChildScrollView(
        padding: safePad.copyWith(
          top: safePad.top + 8,
          bottom: safePad.bottom + 14,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Serwer IP',
              style: AladaWearTheme.labelStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AladaWearColors.medicalSkyBlue,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _urlController,
              style: AladaWearTheme.tabularStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                hintText: 'http://192.168.1.10:4000',
                hintStyle: AladaWearTheme.labelStyle(
                  fontSize: 10,
                  color: AladaWearColors.mutedSlate,
                ),
                filled: true,
                fillColor: AladaWearColors.glassFill,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AladaWearColors.glassBorder,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AladaWearColors.medicalSkyBlue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Quick preset for Android Studio Emulator
            _CompactPillButton(
              label: 'Emulator (10.0.2.2)',
              borderColor: AladaWearColors.glassBorder,
              onTap: () {
                _urlController.text = ServerConfig.defaultBaseUrl;
              },
            ),
            const SizedBox(height: 6),
            // Live /api/health ping button
            _CompactPillButton(
              label: _isPinging ? 'Barlanýar...' : 'Baglanyşygy barla',
              borderColor: AladaWearColors.medicalSkyBlue.withValues(
                alpha: 0.6,
              ),
              textColor: AladaWearColors.medicalSkyBlue,
              onTap: _isPinging ? null : _pingServer,
            ),
            if (_pingResult != null) ...<Widget>[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  StatusDotIndicator(
                    isConnected: _pingResult!.isHealthy,
                    size: 7,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      _pingResult!.messageTk,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AladaWearTheme.labelStyle(
                        fontSize: 10,
                        color: _pingResult!.isHealthy
                            ? AladaWearColors.vitalEmerald
                            : AladaWearColors.coralRed,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: _CompactPillButton(
                    label: 'Ýap',
                    borderColor: AladaWearColors.glassBorder,
                    textColor: AladaWearColors.mutedSlate,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _CompactPillButton(
                    label: _isSaving ? '...' : 'Ýatda sakla',
                    fillColor: AladaWearColors.vitalEmerald,
                    borderColor: AladaWearColors.vitalEmerald,
                    textColor: AladaWearColors.pureWhite,
                    onTap: _isSaving ? null : _saveAndClose,
                  ),
                ),
              ],
            ),
            if (widget.showDemoSkip) ...<Widget>[
              const SizedBox(height: 8),
              _CompactPillButton(
                label: 'Demo geç',
                borderColor: AladaWearColors.amberAlert.withValues(alpha: 0.7),
                textColor: AladaWearColors.amberAlert,
                onTap: () async {
                  Navigator.of(context).pop();
                  await widget.controller.enterDemoHome();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CompactPillButton extends StatelessWidget {
  const _CompactPillButton({
    required this.label,
    required this.borderColor,
    required this.onTap,
    this.fillColor,
    this.textColor = AladaWearColors.pureWhite,
  });

  final String label;
  final Color borderColor;
  final Color? fillColor;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
        decoration: BoxDecoration(
          color: fillColor ?? AladaWearColors.glassFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.0),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AladaWearTheme.labelStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
