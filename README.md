# ShakeLight

A modern, gesture-based flashlight control app that lets you toggle your device's torch with a simple shake motion.

## Features

✨ **Shake Detection** - Detect device motion and vibration with high sensitivity  
💡 **Torch Control** - Toggle your flashlight on/off with a shake or manual switch  
📱 **Background Support** - App continues listening for shake events even when backgrounded  
🎨 **Modern UI** - Clean, intuitive interface with feature toggles  
⚙️ **Easy Configuration** - Enable/disable features with simple toggles  

## How to Use

1. **Enable Shake Detection** - Toggle the "Shake Detection" switch
2. **Shake Your Device** - A quick shake motion will toggle the torch
3. **Manual Control** - Alternatively, use the "Torch Control" toggle to control manually
4. **Background Mode** - The app keeps listening even when closed

## Requirements

- **Android 6.0+** (with BODY_SENSORS and CAMERA permissions)
- **iOS 12.0+**
- Device with accelerometer sensor
- Device with flashlight capability

## Permissions

- `BODY_SENSORS` - Required for accelerometer access (shake detection)
- `CAMERA` - Required for torch/flashlight control

## Installation

### From Source

```bash
git clone https://github.com/yourusername/shakelight.git
cd shakelight
flutter pub get
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

### Build AAB for Play Store

```bash
flutter build appbundle --release
```

## Technical Details

- Built with **Flutter 3.10+** and **Dart**
- Uses `sensors_plus` package for accelerometer data
- Uses `torch_light` package for flashlight control
- Implements `WidgetsBindingObserver` for lifecycle management

## Dependencies

- `flutter`: ^3.10.1
- `sensors_plus`: ^7.0.0
- `torch_light`: ^1.1.0
- `cupertino_icons`: ^1.0.8

## Project Structure

```
lib/
├── main.dart           # Main app UI and feature toggles
├── shake_detector.dart # Shake detection logic
pubspec.yaml          # Dependencies and project configuration
```

## Customization

### Adjust Shake Sensitivity

Edit `lib/shake_detector.dart`:

```dart
ShakeDetector({
  required this.onShake,
  this.threshold = 1.8,  // Lower = more sensitive
  this.cooldownMs = 1000, // Milliseconds between detections
});
```

### Modify Colors

Edit the color values in `lib/main.dart` in the UI widgets.

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Author

**Your Name** - [your.email@example.com](mailto:your.email@example.com)

## Roadmap

- [ ] Custom vibration feedback on shake detection
- [ ] SOS mode (rapid torch flashing)
- [ ] Screen brightness control
- [ ] Accessibility features
- [ ] Multiple language support
- [ ] Settings persistence
- [ ] Analytics and crash reporting

## Support

For support, email your.email@example.com or open an issue on GitHub.

---

**Version:** 1.0.0  
**Last Updated:** January 2026  
**Status:** Ready for Production
