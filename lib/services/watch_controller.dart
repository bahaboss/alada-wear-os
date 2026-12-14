import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:vibration/vibration.dart';

import '../config/server_config.dart';
import '../models/contract_models.dart';

/// Central state & real-time sync controller for ALADA Wear OS.
class WatchController extends ChangeNotifier {
  WatchController({ServerConfig? config}) : config = config ?? ServerConfig();

  final ServerConfig config;

  late Dio _dio;
  io.Socket? _socket;

  WatchScreenState _screenState = WatchScreenState.unpaired;
  bool _isSocketConnected = false;
  bool _isBusy = false;

  // Pairing state
  String _pairingCodeRaw = '482910';

  // Telemetry state
  TelemetryReading _latestTelemetry = const TelemetryReading(
    systolicBp: 124,
    diastolicBp: 82,
    heartRate: 78,
    spo2: 98,
  );

  // Active SOS countdown & rescue state
  String? _activeCallId;
  int _countdownSeconds = AladaContractConstants.sosCountdownSeconds;
  String _sosReasonTk = 'Dawleniýa ýokarlandy!';
  String _brigadeCode = 'B-03';
  int _etaMinutes = 4;
  double _rescueProgress = 0.68;
  String _rescueStatusText = 'Ýolda';

  Timer? _countdownTimer;
  Timer? _demoEtaTimer;

  // Public getters
  WatchScreenState get screenState => _screenState;
  bool get isSocketConnected => _isSocketConnected;
  bool get isBusy => _isBusy;
  String get formattedPairingCode => formatSixDigitCode(_pairingCodeRaw);
  TelemetryReading get latestTelemetry => _latestTelemetry;
  String? get activeCallId => _activeCallId;
  int get countdownSeconds => _countdownSeconds;
  String get sosReasonTk => _sosReasonTk;
  String get brigadeCode => _brigadeCode;
  int get etaMinutes => _etaMinutes;
  double get rescueProgress => _rescueProgress;
  String get rescueStatusText => _rescueStatusText;

  double get countdownProgress =>
      (_countdownSeconds / AladaContractConstants.sosCountdownSeconds).clamp(
        0.0,
        1.0,
      );

  Future<void> initialize() async {
    await config.load();
    _configureDio();
    _screenState = config.isPaired
        ? WatchScreenState.idleHome
        : WatchScreenState.unpaired;
    notifyListeners();

    _connectSocket();
    if (!config.isPaired) {
      unawaited(requestPairingCode());
    } else {
      unawaited(_syncActiveEmergency());
    }
  }

  void _configureDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
        sendTimeout: const Duration(seconds: 5),
        headers: const <String, dynamic>{'Content-Type': 'application/json'},
      ),
    );
  }

  Future<void> updateServerUrl(String newUrl) async {
    await config.saveUrl(newUrl);
    _configureDio();
    _reconnectSocket();
    if (_screenState == WatchScreenState.unpaired) {
      await requestPairingCode();
    }
    notifyListeners();
  }

  void _connectSocket() {
    _disposeSocket();

    final optionBuilder = io.OptionBuilder()
        .setTransports(<String>['websocket'])
        .enableAutoConnect()
        .enableReconnection()
        .setReconnectionAttempts(999)
        .setReconnectionDelay(2000)
        .setAuth(<String, dynamic>{'watchDeviceId': config.watchDeviceId});

    final socket = io.io(config.baseUrl, optionBuilder.build());
    _socket = socket;

    socket.onConnect((_) {
      _isSocketConnected = true;
      // Join watch room per canonical API_CONTRACT.md
      socket.emit('room:join-watch', <String, dynamic>{
        'watchDeviceId': config.watchDeviceId,
      });
      notifyListeners();
    });

    socket.onDisconnect((_) {
      _isSocketConnected = false;
      notifyListeners();
    });

    socket.onConnectError((_) {
      _isSocketConnected = false;
      notifyListeners();
    });

    socket.on('watch:paired', (_) async {
      await config.setPaired(true);
      _screenState = WatchScreenState.idleHome;
      notifyListeners();
    });

    socket.on('telemetry:update', (dynamic data) {
      if (data is Map) {
        _latestTelemetry = TelemetryReading.fromJson(
          Map<String, dynamic>.from(data),
        );
        notifyListeners();
      }
    });

    socket.on('sos:countdown_started', (dynamic data) {
      if (data is Map) {
        final call = EmergencyCallState.fromJson(
          Map<String, dynamic>.from(data),
        );
        if (call.id.isNotEmpty) {
          _activeCallId = call.id;
        }
        _applyCallTelemetry(call);
        _startCountdownLocal(
          seconds:
              call.countdownSeconds ??
              AladaContractConstants.sosCountdownSeconds,
          reasonTk: _resolveReasonTk(call.triggeredBy, call.symptoms),
        );
      }
    });

    socket.on('sos:cancelled', (_) {
      _stopTimersAndVibration();
      _activeCallId = null;
      _screenState = WatchScreenState.idleHome;
      notifyListeners();
    });

    socket.on('sos:new_alert', (dynamic data) {
      if (data is Map) {
        final call = EmergencyCallState.fromJson(
          Map<String, dynamic>.from(data),
        );
        _handleRescueCallState(call);
      }
    });

    socket.on('sos:status_updated', (dynamic data) {
      if (data is Map) {
        final call = EmergencyCallState.fromJson(
          Map<String, dynamic>.from(data),
        );
        _handleRescueCallState(call);
      }
    });

    socket.on('brigade:location_update', (dynamic data) {
      if (data is Map) {
        final update = BrigadeEtaUpdate.fromJson(
          Map<String, dynamic>.from(data),
        );
        _handleBrigadeLocationUpdate(update);
      }
    });
  }

  void _reconnectSocket() {
    _connectSocket();
  }

  void _disposeSocket() {
    _socket?.dispose();
    _socket = null;
    _isSocketConnected = false;
  }

  Future<void> _syncActiveEmergency() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/emergency/active',
        queryParameters: <String, dynamic>{
          'watchDeviceId': config.watchDeviceId,
        },
      );
      final calls = response.data?['data']?['calls'];
      if (calls is List && calls.isNotEmpty && calls.first is Map) {
        final call = EmergencyCallState.fromJson(
          Map<String, dynamic>.from(calls.first as Map),
        );
        if (call.status == AladaContractConstants.statusCountdown) {
          _activeCallId = call.id;
          _startCountdownLocal(
            seconds:
                call.countdownSeconds ??
                AladaContractConstants.sosCountdownSeconds,
            reasonTk: _resolveReasonTk(call.triggeredBy, call.symptoms),
          );
        } else if (!call.isCancelledOrCompleted) {
          _handleRescueCallState(call);
        }
      }
    } catch (_) {
      // Stay in idleHome silently if backend is unreachable.
    }
  }

  /// Requests a 6-digit pairing code from backend; falls back gracefully offline.
  Future<void> requestPairingCode() async {
    _isBusy = true;
    notifyListeners();
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/integrations/watch/request-code',
        data: <String, dynamic>{'watchDeviceId': config.watchDeviceId},
      );
      final code = response.data?['data']?['code']?.toString();
      if (code != null && code.length == 6) {
        _pairingCodeRaw = code;
      }
    } catch (_) {
      // Offline demo fallback so pairing UI always displays a valid 6-digit code.
      if (_pairingCodeRaw.length != 6) {
        final rnd = Random();
        _pairingCodeRaw = (100000 + rnd.nextInt(900000)).toString();
      }
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  /// Pushes watch vitals to `/api/integrations/health-sync` with GPS fallback.
  Future<void> pushTelemetry({
    required int sys,
    required int dia,
    required int hr,
    int oxygen = 98,
    bool fallDetected = false,
  }) async {
    final coords = await _resolveGpsCoordinates();
    final reading = TelemetryReading(
      systolicBp: sys,
      diastolicBp: dia,
      heartRate: hr,
      spo2: oxygen,
      gpsLat: coords.$1,
      gpsLng: coords.$2,
      fallDetected: fallDetected,
      source: AladaContractConstants.sourceAladaWatch,
      recordedAt: DateTime.now().toUtc(),
    );

    _latestTelemetry = reading;
    notifyListeners();

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/integrations/health-sync',
        data: <String, dynamic>{
          'watchDeviceId': config.watchDeviceId,
          'source': AladaContractConstants.sourceAladaWatch,
          'readings': <Map<String, dynamic>>[reading.toHealthSyncItemJson()],
        },
      );

      final latestEval = response.data?['data']?['latestEvaluation'];
      if (latestEval is Map && latestEval['emergencyCall'] is Map) {
        final call = EmergencyCallState.fromJson(
          Map<String, dynamic>.from(latestEval['emergencyCall'] as Map),
        );
        if (call.id.isNotEmpty) {
          _activeCallId = call.id;
        }
      }
    } catch (_) {
      // Offline/demo fallback: continue local threshold evaluation without crashing.
    }

    if (fallDetected) {
      _startCountdownLocal(
        seconds: AladaContractConstants.sosCountdownSeconds,
        reasonTk: 'Ýykylma anyklandy!',
      );
    } else if (sys >= AladaContractConstants.defaultBpThresholdSys ||
        dia >= AladaContractConstants.defaultBpThresholdDia) {
      _startCountdownLocal(
        seconds: AladaContractConstants.sosCountdownSeconds,
        reasonTk: 'Dawleniýa ýokarlandy!',
      );
    } else if (sys <= AladaContractConstants.lowBpThresholdSys) {
      _startCountdownLocal(
        seconds: AladaContractConstants.sosCountdownSeconds,
        reasonTk: 'Dawleniýa peseldi!',
      );
    }
  }

  /// Triggers an immediate SOS dispatch (escalating active countdown or creating a new call).
  Future<void> triggerImmediateSos({
    String reason = 'Gyssagly SOS çagyryşy',
  }) async {
    _stopTimersAndVibration();
    _sosReasonTk = reason;
    _brigadeCode = 'B-03';
    _etaMinutes = 4;
    _rescueProgress = 0.65;
    _rescueStatusText = 'Ýolda';
    _screenState = WatchScreenState.rescueActive;
    notifyListeners();
    unawaited(_vibrateRescueConfirmed());

    try {
      if (_activeCallId != null && _activeCallId!.isNotEmpty) {
        final response = await _dio.post<Map<String, dynamic>>(
          '/api/emergency/$_activeCallId/escalate',
        );
        final data = response.data?['data'];
        if (data is Map) {
          final call = EmergencyCallState.fromJson(
            Map<String, dynamic>.from(data),
          );
          _handleRescueCallState(call);
          return;
        }
      } else {
        final coords = await _resolveGpsCoordinates();
        final response = await _dio.post<Map<String, dynamic>>(
          '/api/emergency/trigger',
          data: <String, dynamic>{
            'watchDeviceId': config.watchDeviceId,
            'triggeredBy': AladaContractConstants.triggerWatchSos,
            'priority': AladaContractConstants.priorityCritical,
            'immediate': true,
            'symptoms': reason,
            'gpsLat': coords.$1,
            'gpsLng': coords.$2,
            'latestBp': _latestTelemetry.formattedBp,
            'latestHr': _latestTelemetry.heartRate,
          },
        );
        final callJson = response.data?['data']?['call'];
        if (callJson is Map) {
          final call = EmergencyCallState.fromJson(
            Map<String, dynamic>.from(callJson),
          );
          _handleRescueCallState(call);
          return;
        }
      }
    } catch (_) {
      // Keep rescueActive visible with offline demo progression if backend is unreachable.
    }

    if (!_isSocketConnected) {
      _startDemoEtaSimulation();
    }
  }

  /// Starts a 20-second Auto-SOS countdown simulating fall detection.
  Future<void> triggerFallDemo() async {
    await pushTelemetry(
      sys: _latestTelemetry.systolicBp,
      dia: _latestTelemetry.diastolicBp,
      hr: 112,
      oxygen: _latestTelemetry.spo2,
      fallDetected: true,
    );
  }

  /// Cancels active SOS countdown locally and on the backend.
  Future<void> cancelSos() async {
    final callIdToCancel = _activeCallId;
    _stopTimersAndVibration();
    _activeCallId = null;
    _screenState = WatchScreenState.idleHome;
    notifyListeners();

    if (callIdToCancel != null && callIdToCancel.isNotEmpty) {
      try {
        await _dio.post<Map<String, dynamic>>(
          '/api/emergency/$callIdToCancel/cancel',
        );
      } catch (_) {
        // Already cancelled locally.
      }
    }
  }

  /// Checks `GET /api/health` for the Settings / Demo Panel connection indicator.
  Future<HealthPingResult> pingHealth() async {
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/health');
      stopwatch.stop();
      final status = response.data?['data']?['status']?.toString();
      final isOk = response.statusCode == 200 && status == 'ok';
      return HealthPingResult(
        isHealthy: isOk,
        messageTk: isOk
            ? 'Baglandy (${stopwatch.elapsedMilliseconds} ms)'
            : 'Serwer çäkli işleýär',
        latencyMs: stopwatch.elapsedMilliseconds,
      );
    } catch (_) {
      stopwatch.stop();
      return const HealthPingResult(
        isHealthy: false,
        messageTk: 'Baglanyşyk ýok',
      );
    }
  }

  /// Lets judges jump straight into the watch home screen without pairing.
  Future<void> enterDemoHome() async {
    await config.setPaired(true);
    _stopTimersAndVibration();
    _screenState = WatchScreenState.idleHome;
    notifyListeners();
  }

  /// Returns to the 6-digit pairing screen to demonstrate live pairing.
  Future<void> resetToPairing() async {
    _stopTimersAndVibration();
    _activeCallId = null;
    await config.resetPairing();
    _screenState = WatchScreenState.unpaired;
    notifyListeners();
    await requestPairingCode();
  }

  /// Resets the watch back to home after an emergency rescue demo completes.
  void resetAfterRescue() {
    _stopTimersAndVibration();
    _activeCallId = null;
    _screenState = WatchScreenState.idleHome;
    notifyListeners();
  }

  void _startCountdownLocal({required int seconds, required String reasonTk}) {
    _stopTimersAndVibration();
    _countdownSeconds = seconds.clamp(1, 60);
    _sosReasonTk = reasonTk;
    _screenState = WatchScreenState.sosCountdown;
    notifyListeners();
    unawaited(_vibrateCountdownPulse());

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds <= 1) {
        timer.cancel();
        _countdownSeconds = 0;
        notifyListeners();
        unawaited(triggerImmediateSos(reason: _sosReasonTk));
      } else {
        _countdownSeconds -= 1;
        notifyListeners();
        if (_countdownSeconds <= 5 || _countdownSeconds % 3 == 0) {
          unawaited(_vibrateCountdownPulse());
        }
      }
    });
  }

  void _handleRescueCallState(EmergencyCallState call) {
    if (call.id.isNotEmpty) {
      _activeCallId = call.id;
    }
    if (call.isCancelledOrCompleted) {
      _stopTimersAndVibration();
      _activeCallId = null;
      _screenState = WatchScreenState.idleHome;
      notifyListeners();
      return;
    }

    _countdownTimer?.cancel();
    if (call.brigadeCode != null && call.brigadeCode!.isNotEmpty) {
      _brigadeCode = call.brigadeCode!;
    }
    if (call.etaMinutes != null) {
      _etaMinutes = max(0, call.etaMinutes!);
    }

    if (call.isArrived || _etaMinutes == 0) {
      _etaMinutes = 0;
      _rescueProgress = 1.0;
      _rescueStatusText = 'Ýetdi';
    } else {
      _rescueStatusText = 'Ýolda';
      _rescueProgress = _estimateProgressFromEta(_etaMinutes);
    }

    _screenState = WatchScreenState.rescueActive;
    notifyListeners();
  }

  void _handleBrigadeLocationUpdate(BrigadeEtaUpdate update) {
    _demoEtaTimer?.cancel();
    _countdownTimer?.cancel();
    if (update.code.isNotEmpty) {
      _brigadeCode = update.code;
    }
    if (update.remainingEtaMin != null) {
      _etaMinutes = max(0, update.remainingEtaMin!);
    }
    if (update.progressPercent != null) {
      _rescueProgress = (update.progressPercent! / 100.0).clamp(0.08, 1.0);
    } else {
      _rescueProgress = _estimateProgressFromEta(_etaMinutes);
    }

    if (_etaMinutes <= 0 || _rescueProgress >= 0.99) {
      _etaMinutes = 0;
      _rescueProgress = 1.0;
      _rescueStatusText = 'Ýetdi';
    } else {
      _rescueStatusText = 'Ýolda';
    }

    _screenState = WatchScreenState.rescueActive;
    notifyListeners();
  }

  void _startDemoEtaSimulation() {
    _demoEtaTimer?.cancel();
    _demoEtaTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (_screenState != WatchScreenState.rescueActive) {
        timer.cancel();
        return;
      }
      if (_etaMinutes > 0) {
        _etaMinutes -= 1;
        _rescueProgress = _estimateProgressFromEta(_etaMinutes);
        _rescueStatusText = _etaMinutes == 0 ? 'Ýetdi' : 'Ýolda';
        notifyListeners();
        if (_etaMinutes == 0) {
          timer.cancel();
          unawaited(_vibrateRescueConfirmed());
        }
      } else {
        timer.cancel();
      }
    });
  }

  void _applyCallTelemetry(EmergencyCallState call) {
    final bp = call.latestBp;
    if (bp != null && bp.contains('/')) {
      final parts = bp.split('/');
      final sys = int.tryParse(parts[0].trim());
      final dia = int.tryParse(parts[1].trim());
      if (sys != null && dia != null) {
        _latestTelemetry = TelemetryReading(
          systolicBp: sys,
          diastolicBp: dia,
          heartRate: call.latestHr ?? _latestTelemetry.heartRate,
          spo2: _latestTelemetry.spo2,
          gpsLat: _latestTelemetry.gpsLat,
          gpsLng: _latestTelemetry.gpsLng,
        );
      }
    }
  }

  Future<(double, double)> _resolveGpsCoordinates() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return (
          AladaContractConstants.fallbackGpsLat,
          AladaContractConstants.fallbackGpsLng,
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return (
          AladaContractConstants.fallbackGpsLat,
          AladaContractConstants.fallbackGpsLng,
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 2),
        ),
      );
      if (position.latitude == 0 && position.longitude == 0) {
        return (
          AladaContractConstants.fallbackGpsLat,
          AladaContractConstants.fallbackGpsLng,
        );
      }
      return (position.latitude, position.longitude);
    } catch (_) {
      return (
        AladaContractConstants.fallbackGpsLat,
        AladaContractConstants.fallbackGpsLng,
      );
    }
  }

  Future<void> _vibrateCountdownPulse() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: 280, amplitude: 220);
      }
    } catch (_) {
      // Ignore vibration errors on emulators without haptic motor.
    }
  }

  Future<void> _vibrateRescueConfirmed() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(pattern: <int>[0, 180, 100, 260]);
      }
    } catch (_) {
      // Ignore vibration errors on emulators without haptic motor.
    }
  }

  void _stopTimersAndVibration() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _demoEtaTimer?.cancel();
    _demoEtaTimer = null;
    unawaited(_cancelVibrationSafely());
  }

  Future<void> _cancelVibrationSafely() async {
    try {
      await Vibration.cancel();
    } catch (_) {
      // Ignore on unsupported devices.
    }
  }

  static double _estimateProgressFromEta(int etaMinutes) {
    if (etaMinutes <= 0) return 1.0;
    return (1.0 - (etaMinutes / 10.0)).clamp(0.25, 0.92);
  }

  static String _resolveReasonTk(String trigger, String? symptoms) {
    if (trigger == AladaContractConstants.triggerWatchFall) {
      return 'Ýykylma anyklandy!';
    }
    if (trigger == AladaContractConstants.triggerBpAnomaly) {
      return 'Dawleniýa ýokarlandy!';
    }
    if (symptoms != null && symptoms.trim().isNotEmpty) {
      return symptoms.trim();
    }
    return 'Gyssagly SOS!';
  }

  static String formatSixDigitCode(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 6) {
      return '${digits.substring(0, 3)} ${digits.substring(3, 6)}';
    }
    return raw;
  }

  @override
  void dispose() {
    _stopTimersAndVibration();
    _disposeSocket();
    super.dispose();
  }
}
