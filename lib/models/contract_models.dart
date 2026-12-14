/// Canonical ALADA backend API & Socket.IO contract models.
/// Strictly aligned 1:1 with `.agent/rules/API_CONTRACT.md`.
library;

class AladaContractConstants {
  static const String brandName = 'ALADA';
  static const int defaultBpThresholdSys = 155;
  static const int defaultBpThresholdDia = 95;
  static const int lowBpThresholdSys = 85;
  static const int sosCountdownSeconds = 20;

  // Synthetic Ashgabat demo coordinates used when emulator GPS is unavailable.
  static const double fallbackGpsLat = 37.9601;
  static const double fallbackGpsLng = 58.3261;

  // Canonical TelemetrySource values
  static const String sourceAladaWatch = 'ALADA_WATCH';
  static const String sourceWatch = 'WATCH';
  static const String sourceManualDemo = 'MANUAL_DEMO';

  // Canonical EmergencyTrigger values
  static const String triggerWatchSos = 'WATCH_SOS';
  static const String triggerWatchFall = 'WATCH_FALL';
  static const String triggerBpAnomaly = 'BP_ANOMALY';

  // Canonical EmergencyPriority values
  static const String priorityCritical = 'CRITICAL';
  static const String priorityHigh = 'HIGH';
  static const String priorityNormal = 'NORMAL';

  // Canonical EmergencyStatus values
  static const String statusCountdown = 'COUNTDOWN';
  static const String statusCancelled = 'CANCELLED';
  static const String statusPending = 'PENDING';
  static const String statusDispatched = 'DISPATCHED';
  static const String statusEnRoute = 'EN_ROUTE';
  static const String statusArrived = 'ARRIVED';
  static const String statusCompleted = 'COMPLETED';
}

enum WatchScreenState { unpaired, idleHome, sosCountdown, rescueActive }

class TelemetryReading {
  const TelemetryReading({
    required this.systolicBp,
    required this.diastolicBp,
    required this.heartRate,
    this.spo2 = 98,
    this.gpsLat = AladaContractConstants.fallbackGpsLat,
    this.gpsLng = AladaContractConstants.fallbackGpsLng,
    this.fallDetected = false,
    this.source = AladaContractConstants.sourceAladaWatch,
    this.recordedAt,
  });

  final int systolicBp;
  final int diastolicBp;
  final int heartRate;
  final int spo2;
  final double gpsLat;
  final double gpsLng;
  final bool fallDetected;
  final String source;
  final DateTime? recordedAt;

  String get formattedBp => '$systolicBp/$diastolicBp';

  bool get isBpAnomaly =>
      systolicBp >= AladaContractConstants.defaultBpThresholdSys ||
      diastolicBp >= AladaContractConstants.defaultBpThresholdDia ||
      systolicBp <= AladaContractConstants.lowBpThresholdSys;

  Map<String, dynamic> toHealthSyncItemJson() {
    return <String, dynamic>{
      'systolicBp': systolicBp,
      'diastolicBp': diastolicBp,
      'heartRate': heartRate,
      'spo2': spo2,
      'gpsLat': gpsLat,
      'gpsLng': gpsLng,
      'fallDetected': fallDetected,
      'recordedAt': (recordedAt ?? DateTime.now().toUtc()).toIso8601String(),
    };
  }

  factory TelemetryReading.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>?;
    return TelemetryReading(
      systolicBp: _asInt(json['systolicBp']) ?? 124,
      diastolicBp: _asInt(json['diastolicBp']) ?? 82,
      heartRate: _asInt(json['heartRate']) ?? 78,
      spo2: _asInt(json['spo2']) ?? 98,
      gpsLat:
          _asDouble(json['gpsLat'] ?? location?['lat']) ??
          AladaContractConstants.fallbackGpsLat,
      gpsLng:
          _asDouble(json['gpsLng'] ?? location?['lng']) ??
          AladaContractConstants.fallbackGpsLng,
      fallDetected: json['fallDetected'] == true,
      source:
          (json['source'] as String?) ??
          AladaContractConstants.sourceAladaWatch,
      recordedAt: _asDateTime(json['recordedAt']),
    );
  }
}

class EmergencyCallState {
  const EmergencyCallState({
    required this.id,
    required this.status,
    this.triggeredBy = AladaContractConstants.triggerWatchSos,
    this.priority = AladaContractConstants.priorityCritical,
    this.symptoms,
    this.latestBp,
    this.latestHr,
    this.brigadeCode,
    this.etaMinutes,
    this.countdownSeconds,
  });

  final String id;
  final String status;
  final String triggeredBy;
  final String priority;
  final String? symptoms;
  final String? latestBp;
  final int? latestHr;
  final String? brigadeCode;
  final int? etaMinutes;
  final int? countdownSeconds;

  bool get isCancelledOrCompleted =>
      status == AladaContractConstants.statusCancelled ||
      status == AladaContractConstants.statusCompleted;

  bool get isArrived => status == AladaContractConstants.statusArrived;

  factory EmergencyCallState.fromJson(Map<String, dynamic> json) {
    final callMap = (json['call'] is Map<String, dynamic>)
        ? json['call'] as Map<String, dynamic>
        : json;
    final assignedBrigade = callMap['assignedBrigade'] as Map<String, dynamic>?;
    final recommended = callMap['recommendedBrigades'] as List<dynamic>?;
    final firstRec =
        (recommended != null &&
            recommended.isNotEmpty &&
            recommended.first is Map<String, dynamic>)
        ? recommended.first as Map<String, dynamic>
        : null;

    return EmergencyCallState(
      id: (callMap['id'] ?? callMap['emergencyId'] ?? json['emergencyId'] ?? '')
          .toString(),
      status:
          (callMap['status'] ??
                  json['status'] ??
                  AladaContractConstants.statusPending)
              .toString(),
      triggeredBy:
          (callMap['triggeredBy'] ?? AladaContractConstants.triggerWatchSos)
              .toString(),
      priority: (callMap['priority'] ?? AladaContractConstants.priorityCritical)
          .toString(),
      symptoms: callMap['symptoms']?.toString(),
      latestBp: callMap['latestBp']?.toString(),
      latestHr: _asInt(callMap['latestHr']),
      brigadeCode:
          (assignedBrigade?['code'] ??
                  callMap['brigadeCode'] ??
                  firstRec?['code'])
              ?.toString(),
      etaMinutes: _asInt(
        callMap['etaMinutes'] ??
            callMap['remainingEtaMin'] ??
            firstRec?['etaMinutes'],
      ),
      countdownSeconds: _asInt(callMap['countdownSeconds']),
    );
  }
}

class BrigadeEtaUpdate {
  const BrigadeEtaUpdate({
    required this.brigadeId,
    required this.code,
    required this.status,
    this.remainingEtaMin,
    this.progressPercent,
    this.emergencyId,
    this.lat,
    this.lng,
    this.updatedAt,
  });

  final String brigadeId;
  final String code;
  final String status;
  final int? remainingEtaMin;
  final double? progressPercent;
  final String? emergencyId;
  final double? lat;
  final double? lng;
  final DateTime? updatedAt;

  factory BrigadeEtaUpdate.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>?;
    return BrigadeEtaUpdate(
      brigadeId: (json['brigadeId'] ?? '').toString(),
      code: (json['code'] ?? 'B-03').toString(),
      status: (json['status'] ?? 'BUSY').toString(),
      remainingEtaMin: _asInt(json['remainingEtaMin'] ?? json['etaMinutes']),
      progressPercent: _asDouble(json['progressPercent']),
      emergencyId: json['emergencyId']?.toString(),
      lat: _asDouble(json['lat'] ?? location?['lat']),
      lng: _asDouble(json['lng'] ?? location?['lng']),
      updatedAt: _asDateTime(json['updatedAt']),
    );
  }
}

class HealthPingResult {
  const HealthPingResult({
    required this.isHealthy,
    required this.messageTk,
    this.latencyMs,
  });

  final bool isHealthy;
  final String messageTk;
  final int? latencyMs;
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value.toString());
}

double? _asDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

DateTime? _asDateTime(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
