import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:torch_light/torch_light.dart';
import 'shake_detector.dart';
import 'services/background_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late ShakeDetector _shakeDetector;
  String _status = "Ready";
  bool _torchOn = false;
  bool _shakeDetectionEnabled = true;
  bool _backgroundModeEnabled = false;
  AppLifecycleState _appLifecycleState = AppLifecycleState.resumed;
  int _shakeCount = 0;

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addObserver(this);
    _loadBackgroundMode();

    _shakeDetector = ShakeDetector(
      onShake: () async {
        if (!_shakeDetectionEnabled) return;
        
        _shakeCount++;
        setState(() {
          _torchOn = !_torchOn;
          _status = _torchOn ? "💡 Torch ON" : "💡 Torch OFF";
        });
        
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

    // Start detector once and keep it running in background
    _shakeDetector.start();
  }

  Future<void> _loadBackgroundMode() async {
    final isEnabled = await BackgroundService.isBackgroundOperationEnabled();
    setState(() {
      _backgroundModeEnabled = isEnabled;
    });
  }

  Future<void> _toggleBackgroundMode(bool value) async {
    setState(() => _backgroundModeEnabled = value);
    if (value) {
      await BackgroundService.enableBackgroundOperation();
      _showSnackBar('Background mode ON - Device will stay awake');
    } else {
      await BackgroundService.disableBackgroundOperation();
      _showSnackBar('Background mode OFF - Device can sleep');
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
    _shakeDetector.stop();
    if (_torchOn) {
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
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Status",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _status,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Shakes",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                _shakeCount.toString(),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Torch",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                _torchOn ? "ON" : "OFF",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: _torchOn ? Colors.orange : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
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
              
              // Shake Detection Feature
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Icon(
                    Icons.vibration,
                    color: _shakeDetectionEnabled
                        ? Colors.blueAccent
                        : Colors.grey,
                  ),
                  title: const Text(
                    "Shake Detection",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _shakeDetectionEnabled
                        ? "Listening for shakes..."
                        : "Disabled",
                    style: TextStyle(
                      color: _shakeDetectionEnabled
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  trailing: Switch(
                    value: _shakeDetectionEnabled,
                    activeThumbColor: Colors.blueAccent,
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
                ),
              ),
              const SizedBox(height: 12),
              
              // Torch Control Feature
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Icon(
                    Icons.flashlight_on,
                    color: _torchOn ? Colors.orange : Colors.grey,
                  ),
                  title: const Text(
                    "Torch Control",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _torchOn ? "Torch is ON" : "Torch is OFF",
                    style: TextStyle(
                      color: _torchOn ? Colors.orange : Colors.grey,
                    ),
                  ),
                  trailing: Switch(
                    value: _torchOn,
                    activeThumbColor: Colors.orange,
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
                ),
              ),
              const SizedBox(height: 12),
              
              // Background Mode Feature
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Icon(
                    Icons.stay_current_landscape,
                    color: _backgroundModeEnabled
                        ? Colors.purple
                        : Colors.grey,
                  ),
                  title: const Text(
                    "Background Mode",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    _backgroundModeEnabled
                        ? "Running in background"
                        : "Disabled",
                    style: TextStyle(
                      color: _backgroundModeEnabled
                          ? Colors.purple
                          : Colors.grey,
                    ),
                  ),
                  trailing: Switch(
                    value: _backgroundModeEnabled,
                    activeColor: Colors.purple,
                    onChanged: (value) => _toggleBackgroundMode(value),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Info Section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Info",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blueAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "App State: ${_appLifecycleState.toString().split('.').last}",
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Shake your device to toggle the torch",
                      style: TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Background Mode: ${_backgroundModeEnabled ? "✅ Enabled" : "❌ Disabled"}",
                      style: TextStyle(
                        fontSize: 12,
                        color: _backgroundModeEnabled ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
