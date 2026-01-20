import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

typedef ShakeCallback = void Function();

class ShakeDetector {
  final ShakeCallback onShake;
  final double threshold;
  final int cooldownMs;

  StreamSubscription? _subscription;
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);

  ShakeDetector({
    required this.onShake,
    this.threshold = 1.8, // 🔥 LOWERED threshold
    this.cooldownMs = 1000,
  });

  void start() {
    _subscription = accelerometerEventStream().listen((event) {
      final gX = event.x / 9.8;
      final gY = event.y / 9.8;
      final gZ = event.z / 9.8;

      final gForce = sqrt(gX * gX + gY * gY + gZ * gZ);

      final now = DateTime.now();
      if (gForce > threshold &&
          now.difference(_lastShake).inMilliseconds > cooldownMs) {
        _lastShake = now;
        if (kDebugMode) {
          print("🔥 SHAKE DETECTED");
        }
        onShake();
      }
    });
  }

  void stop() {
    _subscription?.cancel();
  }
}
