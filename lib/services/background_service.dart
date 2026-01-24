import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:torch_light/torch_light.dart';
import 'dart:async';
import 'dart:math';

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(ShakeLightTaskHandler());
}

class ShakeLightTaskHandler extends TaskHandler {
  StreamSubscription<AccelerometerEvent>? _subscription;
  bool _torchOn = false;
  double _threshold = 1.8;
  
  // Improved shake detection state
  final int _minShakeCount = 2;
  final int _shakeWindowMs = 800;
  final int _cooldownMs = 1000;
  DateTime _lastShakeDetection = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _firstShakeInWindow = DateTime.fromMillisecondsSinceEpoch(0);
  int _shakeCountInWindow = 0;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    if (kDebugMode) {
      print('✅ ShakeLight foreground service started');
    }
    
    // Load threshold from preferences
    try {
      final prefs = await SharedPreferences.getInstance();
      _threshold = prefs.getDouble('shake_threshold') ?? 1.8;
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Error loading threshold: $e');
      }
    }
    
    // Start listening to accelerometer with improved detection logic
    _subscription = accelerometerEventStream().listen((event) async {
      await _processAccelerometerEvent(event);
    });
  }

  /// Improved shake detection - requires multiple shakes within time window
  Future<void> _processAccelerometerEvent(AccelerometerEvent event) async {
    // Convert acceleration to g-force units
    final gX = event.x / 9.8;
    final gY = event.y / 9.8;
    final gZ = event.z / 9.8;

    // Calculate total g-force magnitude
    final gForce = sqrt(gX * gX + gY * gY + gZ * gZ);

    final now = DateTime.now();

    // Skip if we're in cooldown period
    if (now.difference(_lastShakeDetection).inMilliseconds < _cooldownMs) {
      return;
    }

    // Check if g-force exceeds threshold
    if (gForce > _threshold) {
      final timeSinceFirstShake = now.difference(_firstShakeInWindow).inMilliseconds;

      if (timeSinceFirstShake > _shakeWindowMs) {
        // Time window expired - reset and start new window
        _firstShakeInWindow = now;
        _shakeCountInWindow = 1;
        
        if (kDebugMode) {
          print('📱 Shake 1/$_minShakeCount detected (g-force: ${gForce.toStringAsFixed(2)})');
        }
      } else {
        // Within time window - increment shake count
        _shakeCountInWindow++;
        
        if (kDebugMode) {
          print('📱 Shake $_shakeCountInWindow/$_minShakeCount detected (g-force: ${gForce.toStringAsFixed(2)})');
        }

        // Check if we've reached the minimum shake count
        if (_shakeCountInWindow >= _minShakeCount) {
          // Intentional shake detected! Toggle torch
          _lastShakeDetection = now;
          _shakeCountInWindow = 0;
          
          if (kDebugMode) {
            print('✅ INTENTIONAL SHAKE - Toggling torch');
          }
          
          await _toggleTorch();
        }
      }
    }
  }

  Future<void> _toggleTorch() async {
    try {
      _torchOn = !_torchOn;
      if (_torchOn) {
        await TorchLight.enableTorch();
        if (kDebugMode) {
          print('💡 Torch ON (Background Service)');
        }
      } else {
        await TorchLight.disableTorch();
        if (kDebugMode) {
          print('💡 Torch OFF (Background Service)');
        }
      }
      
      // Update notification
      FlutterForegroundTask.updateService(
        notificationTitle: 'ShakeLight Active',
        notificationText: _torchOn ? '💡 Torch ON' : 'Shake to toggle torch',
      );
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Torch error in background: $e');
      }
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Check if threshold has changed
    SharedPreferences.getInstance().then((prefs) {
      final newThreshold = prefs.getDouble('shake_threshold') ?? 1.8;
      if (newThreshold != _threshold) {
        _threshold = newThreshold;
        if (kDebugMode) {
          print('Updated threshold to: $_threshold');
        }
      }
    });
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool stopBackgroundTask) async {
    if (kDebugMode) {
      print('✅ ShakeLight foreground service destroyed');
    }
    await _subscription?.cancel();
    
    // Turn off torch when service stops
    if (_torchOn) {
      try {
        await TorchLight.disableTorch();
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Error disabling torch: $e');
        }
      }
    }
  }

  @override
  void onNotificationButtonPressed(String id) {
    // Handle notification button presses if needed
  }

  @override
  void onNotificationPressed() {
    FlutterForegroundTask.launchApp('/');
  }
}

class BackgroundService {
  static const String _shakeDetectionEnabledKey = 'shake_detection_enabled';
  static const String _thresholdKey = 'shake_threshold';

  /// Enable background operation - prevent device from sleeping
  static Future<void> enableBackgroundOperation() async {
    try {
      // Start foreground service
      if (!await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.startService(
          notificationTitle: 'ShakeLight is Active',
          notificationText: 'Shake detection is running in background',
          callback: startCallback,
        );
      }
      
      // Save preference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_shakeDetectionEnabledKey, true);
      
      if (kDebugMode) {
        print('✅ Background operation enabled - Foreground service running');
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Background operation error: $e');
      }
    }
  }

  /// Disable background operation - allow device to sleep
  static Future<void> disableBackgroundOperation() async {
    try {
      // Stop foreground service
      await FlutterForegroundTask.stopService();
      
      // Save preference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_shakeDetectionEnabledKey, false);
      
      if (kDebugMode) {
        print('✅ Background operation disabled - Foreground service stopped');
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Background operation error: $e');
      }
    }
  }

  /// Check if background operation is enabled
  static Future<bool> isBackgroundOperationEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_shakeDetectionEnabledKey) ?? false;
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Error checking background status: $e');
      }
      return false;
    }
  }

  /// Initialize background service
  static Future<void> initialize() async {
    // Initialize foreground task
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'shakelight_service',
        channelName: 'ShakeLight Background Service',
        channelDescription: 'Keeps ShakeLight running in the background',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000),
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );

    final isEnabled = await isBackgroundOperationEnabled();
    if (isEnabled) {
      await enableBackgroundOperation();
    }
  }

  /// Save shake threshold
  static Future<void> saveThreshold(double threshold) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_thresholdKey, threshold);
  }

  /// Get shake threshold
  static Future<double> getThreshold() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_thresholdKey) ?? 1.8;
  }
}
