import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:torch_light/torch_light.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'shake_detector.dart';
import 'services/background_service.dart';
import 'models/shake_event.dart';
import 'widgets/status_card.dart';
import 'widgets/feature_toggle_card.dart';
import 'widgets/sensitivity_slider.dart';
import 'widgets/shake_history_list.dart';
import 'widgets/info_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  ShakeDetector? _shakeDetector;
  String _status = "Ready";
  bool _torchOn = false;
  bool _shakeDetectionEnabled = true;
  bool _backgroundModeEnabled = false;
  AppLifecycleState _appLifecycleState = AppLifecycleState.resumed;
  int _shakeCount = 0;
  double _shakeThreshold = 1.8;
  List<ShakeEvent> _shakeEvents = [];

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final isEnabled = await BackgroundService.isBackgroundOperationEnabled();
    final threshold = await BackgroundService.getThreshold();
    
    // Load saved events
    await _loadEvents();
    
    setState(() {
      _backgroundModeEnabled = isEnabled;
      _shakeThreshold = threshold;
    });
    
    // Only init local detector if background service is disabled
    if (!_backgroundModeEnabled) {
      _initShakeDetector();
    }
  }

  Future<void> _loadEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final eventsJson = prefs.getString('shake_events');
      if (eventsJson != null) {
        final List<dynamic> decoded = jsonDecode(eventsJson);
        _shakeEvents = decoded.map((e) => ShakeEvent.fromJson(e)).toList();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading events: $e');
      }
    }
  }

  Future<void> _saveEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final eventsJson = jsonEncode(_shakeEvents.map((e) => e.toJson()).toList());
      await prefs.setString('shake_events', eventsJson);
    } catch (e) {
      if (kDebugMode) {
        print('Error saving events: $e');
      }
    }
  }

  void _initShakeDetector() {
    _shakeDetector = ShakeDetector(
      threshold: _shakeThreshold,
      onShake: (ShakeEvent event) async {
        if (!_shakeDetectionEnabled) return;
        
        _shakeCount++;
        _torchOn = event.torchOn;
        
        // Add event to history
        setState(() {
          _shakeEvents.insert(0, event);
          // Keep only last 50 events
          if (_shakeEvents.length > 50) {
            _shakeEvents = _shakeEvents.sublist(0, 50);
          }
          _status = _torchOn ? "💡 Torch ON" : "💡 Torch OFF";
        });
        
        // Save events to storage
        _saveEvents();
        
        try {
          if (_torchOn) {
            await TorchLight.enableTorch();
          } else {
            await TorchLight.disableTorch();
          }
        } catch (e) {
          if (kDebugMode) {
            print("Torch error: $e");
          }
        }
      },
    );

    _shakeDetector?.start();
  }

  Future<void> _updateThreshold(double newThreshold) async {
    await BackgroundService.saveThreshold(newThreshold);
    setState(() {
      _shakeThreshold = newThreshold;
    });
    
    // Restart detector with new threshold (only if not using background service)
    if (!_backgroundModeEnabled) {
      _shakeDetector?.stop();
      _initShakeDetector();
    }
    
    _showSnackBar('Shake sensitivity updated to ${newThreshold.toStringAsFixed(1)}');
  }

  Future<void> _toggleBackgroundMode(bool value) async {
    setState(() => _backgroundModeEnabled = value);
    if (value) {
      // Stop local detector and start foreground service
      _shakeDetector?.stop();
      _shakeDetector = null;
      await BackgroundService.enableBackgroundOperation();
      _showSnackBar('Background mode ON - Works in all app states');
    } else {
      // Stop foreground service and start local detector
      await BackgroundService.disableBackgroundOperation();
      _initShakeDetector();
      _showSnackBar('Background mode OFF - Works only when app is open');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _shakeDetector?.stop();
    if (_torchOn && !_backgroundModeEnabled) {
      TorchLight.disableTorch();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _appLifecycleState = state;
    });
    if (kDebugMode) {
      print("AppLifecycleState changed to: $state");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ShakeLight"),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Card
              StatusCard(
                status: _status,
                shakeCount: _shakeCount,
                torchOn: _torchOn,
              ),
              const SizedBox(height: 24),
              
              // Features Section
              const Text(
                "Features",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              
              // Shake Detection Toggle
              FeatureToggleCard(
                icon: Icons.vibration,
                iconColor: _shakeDetectionEnabled ? Colors.blueAccent : Colors.grey,
                title: "Shake Detection",
                subtitle: _shakeDetectionEnabled ? "Listening for shakes..." : "Disabled",
                subtitleColor: _shakeDetectionEnabled ? Colors.green : Colors.red,
                value: _shakeDetectionEnabled,
                activeColor: Colors.blueAccent,
                onChanged: (value) {
                  setState(() {
                    _shakeDetectionEnabled = value;
                    if (!value) {
                      _status = "Shake Detection OFF";
                      if (_torchOn) {
                        TorchLight.disableTorch();
                        _torchOn = false;
                      }
                    } else {
                      _status = "Ready";
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              
              // Torch Control Toggle
              FeatureToggleCard(
                icon: Icons.flashlight_on,
                iconColor: _torchOn ? Colors.orange : Colors.grey,
                title: "Torch Control",
                subtitle: _torchOn ? "Torch is ON" : "Torch is OFF",
                subtitleColor: _torchOn ? Colors.orange : Colors.grey,
                value: _torchOn,
                activeColor: Colors.orange,
                onChanged: _shakeDetectionEnabled
                    ? (value) async {
                        setState(() => _torchOn = value);
                        try {
                          if (value) {
                            await TorchLight.enableTorch();
                          } else {
                            await TorchLight.disableTorch();
                          }
                        } catch (e) {
                          if (kDebugMode) {
                            print("Torch error: $e");
                          }
                        }
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              
              // Background Mode Toggle
              FeatureToggleCard(
                icon: Icons.stay_current_landscape,
                iconColor: _backgroundModeEnabled ? Colors.purple : Colors.grey,
                title: "Background Mode",
                subtitle: _backgroundModeEnabled ? "Running in background" : "Disabled",
                subtitleColor: _backgroundModeEnabled ? Colors.purple : Colors.grey,
                value: _backgroundModeEnabled,
                activeColor: Colors.purple,
                onChanged: (value) => _toggleBackgroundMode(value),
              ),
              const SizedBox(height: 24),
              
              // Settings Section
              const Text(
                "Settings",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              
              // Shake Sensitivity Slider
              SensitivitySlider(
                threshold: _shakeThreshold,
                onChanged: (value) {
                  setState(() => _shakeThreshold = value);
                },
                onChangeEnd: (value) {
                  _updateThreshold(value);
                },
              ),
              const SizedBox(height: 24),
              
              // Shake History List
              ShakeHistoryList(
                events: _shakeEvents,
                onClear: () {
                  setState(() => _shakeEvents.clear());
                  _saveEvents();
                },
              ),
              const SizedBox(height: 24),
              
              // Info Section
              InfoSection(
                appState: _appLifecycleState.toString().split('.').last,
                backgroundModeEnabled: _backgroundModeEnabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
