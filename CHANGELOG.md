# Changelog

All notable changes to ShakeLight will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-20

### Added
- **Shake Detection** - Real-time accelerometer monitoring for device motion detection
- **Torch Control** - Toggle device flashlight with shake gesture or manual switch
- **Background Support** - App continues listening for shake events when backgrounded
- **Modern UI** - Material Design interface with feature toggles and status indicators
- **Feature Management** - Enable/disable shake detection and torch control independently
- **Shake Counter** - Display count of detected shakes during session
- **Status Display** - Real-time status updates showing current torch state
- **App Lifecycle Monitoring** - Track app state (foreground/background)
- **Clean Codebase** - Well-structured, documented code ready for maintenance
- **Android Support** - Full support for Android 6.0+
- **iOS Support** - Ready for iOS 12.0+

### Features
- Configurable shake sensitivity (threshold: 1.8 G-force by default)
- Cooldown between detections (1000ms default) to prevent false positives
- Dual control: Manual toggle switch + shake gesture
- Responsive UI with visual feedback
- Professional app icon and branding
- Comprehensive documentation and publishing guides

### Permissions
- `BODY_SENSORS` - For accelerometer access
- `CAMERA` - For flashlight/torch control

### Dependencies
- `flutter`: ^3.10.1
- `sensors_plus`: ^7.0.0
- `torch_light`: ^1.1.0
- `cupertino_icons`: ^1.0.8

### Technical
- Implemented `ShakeDetector` class for gesture detection
- Implemented `WidgetsBindingObserver` for lifecycle management
- Proper resource cleanup on app disposal
- No async dispose operations (prevents FlutterJNI detachment)
- Persistent sensor stream for background operation

---

## Planned Features (Future Releases)

### [1.1.0] - Upcoming
- [ ] Custom vibration feedback on shake detection
- [ ] Settings persistence (SharedPreferences)
- [ ] Adjustable shake sensitivity slider
- [ ] Cooldown timer adjustment
- [ ] Dark mode support
- [ ] Localization support (multiple languages)

### [1.2.0] - Future
- [ ] SOS mode (rapid torch flashing)
- [ ] Screen brightness control
- [ ] Accessibility features (larger text, high contrast)
- [ ] Notification badge for shake detection status
- [ ] Firebase Crashlytics integration
- [ ] Analytics (anonymous, privacy-respecting)

### [2.0.0] - Long-term
- [ ] Multi-shake patterns (e.g., double-shake for different actions)
- [ ] Voice control integration
- [ ] Customizable actions (call emergency, take photo, etc.)
- [ ] Widget support
- [ ] Tablet optimization
- [ ] Offline-first design

---

## Known Issues

### Version 1.0.0
- None reported yet

### Fixed in Development
- ✅ Sensor re-registration spam on app lifecycle changes
- ✅ FlutterJNI detachment warnings
- ✅ Async dispose causing lifecycle issues

---

## Migration Guide

### From 0.x to 1.0.0
This is the initial release. No migration needed.

---

## Support

For bug reports, feature requests, or issues:
- GitHub Issues: https://github.com/yourusername/shakelight/issues
- Email: your.email@example.com

---

## Contributors

- **Initial Development** - Your Name
- Special thanks to the Flutter and Dart communities

---

## License

ShakeLight is licensed under the MIT License.
See [LICENSE.md](LICENSE.md) for details.

---

## Release Checklist

- [ ] Update version in `pubspec.yaml`
- [ ] Update this CHANGELOG.md
- [ ] Run all tests: `flutter test`
- [ ] Build release: `flutter build appbundle --release`
- [ ] Tag release in git: `git tag -a v1.0.0`
- [ ] Upload to Google Play Console
- [ ] Upload to App Store Connect
- [ ] Post release notes
- [ ] Announce on social media

---

**Current Stable Version:** 1.0.0  
**Last Updated:** January 2026
