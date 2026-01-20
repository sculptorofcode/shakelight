import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:torch_light/torch_light.dart';
import 'shake_detector.dart';
import 'splash_screen.dart';

void main() {
  runApp(const SplashScreen());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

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
  int _shakeCount = 0;

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addObserver(this);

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
            ],
          ),
        ),
      ),
    );
  }
}
