import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'models/shake_event.dart';

typedef ShakeCallback = void Function(ShakeEvent event);

/// Production-grade shake detector that distinguishes intentional shakes
/// from accidental movements (walking, pocket vibration, minor device motion).
///
/// **How it works:**
/// 1. Monitors accelerometer data for high g-force events
/// 2. Counts consecutive shakes within a time window (shakeWindowMs)
/// 3. Triggers callback only after minimum shake count is reached
/// 4. Implements cooldown period to prevent rapid re-triggering
/// 5. Auto-resets shake count if time window expires
/// 6. Logs shake events with detailed information
///
/// **Configuration:**
/// - threshold: G-force threshold (1.5-1.8 recommended for intentional shakes)
/// - minShakeCount: Minimum consecutive shakes required (default: 2)
/// - shakeWindowMs: Time window for counting shakes (default: 800ms)
/// - cooldownMs: Post-detection cooldown period (default: 1000ms)
class ShakeDetector {
  // Callback to invoke when intentional shake is detected
  final ShakeCallback onShake;

  // G-force threshold - higher = less sensitive to minor movements
  final double threshold;

  // Minimum number of shakes required within time window
  final int minShakeCount;

  // Time window (ms) to count consecutive shakes
  final int shakeWindowMs;

  // Cooldown period (ms) after successful detection
  final int cooldownMs;

  // Internal state
  StreamSubscription<AccelerometerEvent>? _subscription;
  DateTime _lastShakeDetection = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _firstShakeInWindow = DateTime.fromMillisecondsSinceEpoch(0);
  int _shakeCountInWindow = 0;
  double _peakGForce = 0.0;
  bool _currentTorchState = false;

  ShakeDetector({
    required this.onShake,
    this.threshold = 1.8,
    this.minShakeCount = 2,
    this.shakeWindowMs = 800,
    this.cooldownMs = 1000,
  }) : assert(minShakeCount >= 1, 'minShakeCount must be at least 1'),
       assert(threshold > 0, 'threshold must be positive'),
       assert(shakeWindowMs > 0, 'shakeWindowMs must be positive'),
       assert(cooldownMs >= 0, 'cooldownMs must be non-negative');

  /// Start listening to accelerometer events
  void start() {
    _subscription = accelerometerEventStream().listen((event) {
      _processAccelerometerEvent(event);
    });
  }

  /// Process each accelerometer event to detect intentional shakes
  void _processAccelerometerEvent(AccelerometerEvent event) {
    // Convert acceleration to g-force units
    final gX = event.x / 9.8;
    final gY = event.y / 9.8;
    final gZ = event.z / 9.8;

    // Calculate total g-force magnitude
    final gForce = sqrt(gX * gX + gY * gY + gZ * gZ);

    final now = DateTime.now();

    // Skip if we're in cooldown period (prevents rapid re-triggering)
    if (now.difference(_lastShakeDetection).inMilliseconds < cooldownMs) {
      return;
    }

    // Check if g-force exceeds threshold (potential shake detected)
    if (gForce > threshold) {
      // Check if this shake is within the time window
      final timeSinceFirstShake = now
          .difference(_firstShakeInWindow)
          .inMilliseconds;

      if (timeSinceFirstShake > shakeWindowMs) {
        // Time window expired - reset and start new window
        _firstShakeInWindow = now;
        _shakeCountInWindow = 1;
        _peakGForce = gForce;

        if (kDebugMode) {
          print(
            '📱 Shake 1/$minShakeCount detected (g-force: ${gForce.toStringAsFixed(2)})',
          );
        }
      } else {
        // Within time window - increment shake count
        _shakeCountInWindow++;
        _peakGForce = max(_peakGForce, gForce);

        if (kDebugMode) {
          print(
            '📱 Shake $_shakeCountInWindow/$minShakeCount detected (g-force: ${gForce.toStringAsFixed(2)})',
          );
        }

        // Check if we've reached the minimum shake count
        if (_shakeCountInWindow >= minShakeCount) {
          // Intentional shake detected! Trigger callback
          _lastShakeDetection = now;
          _currentTorchState = !_currentTorchState;

          // Create event with details
          final event = ShakeEvent(
            timestamp: now,
            torchOn: _currentTorchState,
            gForce: _peakGForce,
            shakeCount: _shakeCountInWindow,
          );

          _shakeCountInWindow = 0; // Reset for next detection
          _peakGForce = 0.0;

          if (kDebugMode) {
            print('✅ INTENTIONAL SHAKE CONFIRMED - Triggering action');
          }

          onShake(event);
        }
      }
    }
  }

  /// Stop listening to accelerometer events
  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _resetState();
  }

  /// Reset internal state
  void _resetState() {
    _shakeCountInWindow = 0;
    _firstShakeInWindow = DateTime.fromMillisecondsSinceEpoch(0);
  }
}
