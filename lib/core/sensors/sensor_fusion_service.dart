import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:sensors_plus/sensors_plus.dart';

enum MagneticHealth { good, weak, interference }

class SensorSnapshot {
  final double trueHeadingDeg; // Corrected by WMM declination
  final double magneticHeadingDeg;
  final double pitchDeg; // Device tilt front/back (-90..+90)
  final double rollDeg; // Device tilt left/right (-180..+180)
  final double fieldStrengthUt; // Healthy Earth field: 25..65 uT
  final double? pressureHpa;
  final MagneticHealth health;
  final bool needsCalibration;
  final bool isQiblaLocked;

  const SensorSnapshot({
    required this.trueHeadingDeg,
    required this.magneticHeadingDeg,
    required this.pitchDeg,
    required this.rollDeg,
    required this.fieldStrengthUt,
    this.pressureHpa,
    required this.health,
    required this.needsCalibration,
    required this.isQiblaLocked,
  });
}

/// Automatic 60 FPS sensor fusion pipeline for the 2.5D Astrolabe & Qibla Compass.
class SensorFusionService {
  final StreamController<SensorSnapshot> _controller = StreamController<SensorSnapshot>.broadcast();
  StreamSubscription? _compassSub;
  StreamSubscription? _accelSub;
  StreamSubscription? _magSub;
  StreamSubscription? _baroSub;

  double _rawHeading = 0.0;
  double _smoothedHeading = 0.0;
  double _pitch = 0.0;
  double _roll = 0.0;
  double _fieldUt = 42.0;
  double? _pressureHpa;
  double _declinationDeg = 3.4;
  double _qiblaBearingDeg = 109.2;
  bool _wasLocked = false;

  Stream<SensorSnapshot> get stream => _controller.stream;

  void configure({required double declinationDeg, required double qiblaBearingDeg}) {
    _declinationDeg = declinationDeg;
    _qiblaBearingDeg = qiblaBearingDeg;
  }

  void start() {
    _compassSub = FlutterCompass.events?.listen((event) {
      if (event.heading == null) return;
      _rawHeading = ((event.heading! % 360) + 360) % 360;
      _emit();
    });

    _accelSub = accelerometerEventStream().listen((e) {
      // Smooth tilt angles for 2.5D specular highlight & parallax shadow
      final targetPitch = math.atan2(-e.y, math.sqrt(e.x * e.x + e.z * e.z)) * 180.0 / math.pi;
      final targetRoll = math.atan2(e.x, e.z) * 180.0 / math.pi;
      _pitch = _pitch + 0.14 * (targetPitch - _pitch);
      _roll = _roll + 0.14 * (targetRoll - _roll);
      _emit();
    });

    _magSub = magnetometerEventStream().listen((m) {
      _fieldUt = math.sqrt(m.x * m.x + m.y * m.y + m.z * m.z);
    });

    _baroSub = barometerEventStream().listen(
      (b) => _pressureHpa = b.pressure,
      onError: (_) => _pressureHpa = null, // Devices without barometer gracefully fallback
    );
  }

  double _shortestAngleLerp(double current, double target, double alpha) {
    final diff = ((target - current + 540.0) % 360.0) - 180.0;
    return ((current + alpha * diff) % 360.0 + 360.0) % 360.0;
  }

  void _emit() {
    _smoothedHeading = _shortestAngleLerp(_smoothedHeading, _rawHeading, 0.18);
    final trueHeading = ((_smoothedHeading + _declinationDeg) % 360.0 + 360.0) % 360.0;

    final MagneticHealth health;
    if (_fieldUt < 20.0) {
      health = MagneticHealth.weak;
    } else if (_fieldUt > 68.0) {
      health = MagneticHealth.interference;
    } else {
      health = MagneticHealth.good;
    }

    final deltaQibla = ((_qiblaBearingDeg - trueHeading + 540.0) % 360.0) - 180.0;
    final locked = deltaQibla.abs() <= 1.5 && health == MagneticHealth.good;
    if (locked && !_wasLocked) {
      HapticFeedback.mediumImpact();
    }
    _wasLocked = locked;

    if (!_controller.isClosed) {
      _controller.add(SensorSnapshot(
        trueHeadingDeg: trueHeading,
        magneticHeadingDeg: _smoothedHeading,
        pitchDeg: _pitch,
        rollDeg: _roll,
        fieldStrengthUt: _fieldUt,
        pressureHpa: _pressureHpa,
        health: health,
        needsCalibration: health != MagneticHealth.good,
        isQiblaLocked: locked,
      ));
    }
  }

  void dispose() {
    _compassSub?.cancel();
    _accelSub?.cancel();
    _magSub?.cancel();
    _baroSub?.cancel();
    _controller.close();
  }
}
