import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackgroundService {
  static const String _shakeDetectionEnabledKey = 'shake_detection_enabled';

  /// Enable background operation - prevent device from sleeping
  static Future<void> enableBackgroundOperation() async {
    try {
      // Keep device awake
      await WakelockPlus.enable();
      
      // Save preference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_shakeDetectionEnabledKey, true);
      
      print('✅ Background operation enabled - Device will stay awake');
    } catch (e) {
      print('⚠️ Background operation error: $e');
    }
  }

  /// Disable background operation - allow device to sleep
  static Future<void> disableBackgroundOperation() async {
    try {
      // Allow device to sleep
      await WakelockPlus.disable();
      
      // Save preference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_shakeDetectionEnabledKey, false);
      
      print('✅ Background operation disabled - Device can sleep');
    } catch (e) {
      print('⚠️ Background operation error: $e');
    }
  }

  /// Check if background operation is enabled
  static Future<bool> isBackgroundOperationEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_shakeDetectionEnabledKey) ?? false;
    } catch (e) {
      print('⚠️ Error checking background status: $e');
      return false;
    }
  }

  /// Initialize background service
  static Future<void> initialize() async {
    final isEnabled = await isBackgroundOperationEnabled();
    if (isEnabled) {
      await enableBackgroundOperation();
    }
  }
}
