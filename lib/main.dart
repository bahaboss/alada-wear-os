import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wear_plus/wear_plus.dart';

import 'models/contract_models.dart';
import 'screens/countdown_sos_screen.dart';
import 'screens/demo_panel_screen.dart';
import 'screens/home_watch_screen.dart';
import 'screens/pairing_screen.dart';
import 'screens/rescue_eta_screen.dart';
import 'services/watch_controller.dart';
import 'theme/alada_wear_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = WatchController();
  await controller.initialize();
  runApp(AladaWatchApp(controller: controller));
}

class AladaWatchApp extends StatefulWidget {
  const AladaWatchApp({super.key, required this.controller});

  final WatchController controller;

  @override
  State<AladaWatchApp> createState() => _AladaWatchAppState();
}

class _AladaWatchAppState extends State<AladaWatchApp> {
  final PageController _homePageController = PageController();

  @override
  void dispose() {
    _homePageController.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ALADA Watch',
      debugShowCheckedModeBanner: false,
      theme: AladaWearTheme.build(),
      home: Scaffold(
        backgroundColor: AladaWearColors.oledBlack,
        body: WatchShape(
          builder: (context, shape, _) {
            return AmbientMode(
              builder: (context, mode, _) {
                return ListenableBuilder(
                  listenable: widget.controller,
                  builder: (context, _) {
                    if (mode == WearMode.ambient) {
                      return _AmbientWatchView(controller: widget.controller);
                    }
                    return _ActiveWatchView(
                      controller: widget.controller,
                      homePageController: _homePageController,
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ActiveWatchView extends StatelessWidget {
  const _ActiveWatchView({
    required this.controller,
    required this.homePageController,
  });

  final WatchController controller;
  final PageController homePageController;

  @override
  Widget build(BuildContext context) {
    final Widget activeChild = switch (controller.screenState) {
      WatchScreenState.unpaired => PairingScreen(
        key: const ValueKey<String>('unpaired'),
        controller: controller,
      ),
      WatchScreenState.idleHome => PageView(
        key: const ValueKey<String>('idleHome'),
        controller: homePageController,
        children: <Widget>[
          HomeWatchScreen(controller: controller),
          DemoPanelScreen(controller: controller),
        ],
      ),
      WatchScreenState.sosCountdown => CountdownSosScreen(
        key: const ValueKey<String>('sosCountdown'),
        controller: controller,
      ),
      WatchScreenState.rescueActive => RescueEtaScreen(
        key: const ValueKey<String>('rescueActive'),
        controller: controller,
      ),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: activeChild,
    );
  }
}

/// Ultra-low-power Wear OS Ambient Mode: pure #000000 OLED with dimmed clock + last BP.
class _AmbientWatchView extends StatefulWidget {
  const _AmbientWatchView({required this.controller});

  final WatchController controller;

  @override
  State<_AmbientWatchView> createState() => _AmbientWatchViewState();
}

class _AmbientWatchViewState extends State<_AmbientWatchView> {
  late DateTime _now;
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  String _formatClock(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final side = size.shortestSide;
    final bp = widget.controller.latestTelemetry.formattedBp;

    return Container(
      color: AladaWearColors.oledBlack,
      alignment: Alignment.center,
      padding: AladaWearTheme.circularSafePadding(size),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'ALADA',
            style: AladaWearTheme.labelStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.6,
              color: AladaWearColors.dimAmbient,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _formatClock(_now),
            style: AladaWearTheme.tabularStyle(
              fontSize: (side * 0.21).clamp(32.0, 46.0),
              fontWeight: FontWeight.w700,
              color: const Color(0xFFB0BEC5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            bp,
            style: AladaWearTheme.tabularStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AladaWearColors.dimAmbient,
            ),
          ),
        ],
      ),
    );
  }
}
