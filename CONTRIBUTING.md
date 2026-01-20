# Contributing to ShakeLight

Thank you for your interest in contributing to ShakeLight! We welcome contributions from everyone. This document provides guidelines and instructions for contributing to the project.

## Code of Conduct

- Be respectful and inclusive
- Provide constructive feedback
- Focus on ideas, not individuals
- Help create a welcoming environment

## Getting Started

### Prerequisites
- Flutter 3.10.1 or higher
- Dart SDK
- Android SDK (for Android development)
- Xcode (for iOS development)
- Git

### Setting Up Development Environment

```bash
# Clone the repository
git clone https://github.com/yourusername/shakelight.git
cd shakelight

# Get dependencies
flutter pub get

# Run the app
flutter run
```

### Running Tests

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Analyze code quality
flutter analyze

# Format code
flutter format lib/ test/
```

## How to Contribute

### 1. Report Bugs

Found a bug? Please create an issue with:
- **Title**: Clear, descriptive bug title
- **Description**: Detailed explanation of the issue
- **Steps to Reproduce**: Step-by-step instructions
- **Expected Behavior**: What should happen
- **Actual Behavior**: What actually happens
- **Screenshots/Videos**: If applicable
- **Environment**: Device, OS version, Flutter version

### 2. Suggest Features

Have an idea? Open an issue with:
- **Title**: Feature request title
- **Description**: Clear explanation of the feature
- **Use Case**: Why this feature is needed
- **Proposed Solution**: How it should work
- **Alternatives**: Other approaches considered

### 3. Submit Code Changes

#### Branch Naming Convention
```
feature/short-description    # New features
bugfix/short-description    # Bug fixes
docs/short-description      # Documentation updates
refactor/short-description  # Code refactoring
```

#### Commit Messages
- Use present tense ("Add feature" not "Added feature")
- Use imperative mood ("Move cursor to..." not "Moves cursor to...")
- Limit the first line to 72 characters
- Reference issues and pull requests liberally after the first line

Examples:
```
Add shake sensitivity slider
Fix accelerometer stream detachment warning
Update README with installation instructions
Refactor ShakeDetector class
```

#### Pull Request Process

1. **Fork the repository** and create your branch from `main`
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**
   - Keep commits small and focused
   - Write clear commit messages
   - Add/update tests for new functionality

3. **Test your changes**
   ```bash
   flutter analyze
   flutter format lib/
   flutter test
   ```

4. **Ensure code quality**
   ```bash
   flutter analyze --no-pub-suppress-pending-major-version-constraint
   ```

5. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Open a Pull Request**
   - Use a clear, descriptive title
   - Reference related issues
   - Describe your changes clearly
   - Include any breaking changes
   - Add screenshots/videos if UI changes

7. **Respond to feedback**
   - Address review comments
   - Push additional commits if needed
   - Be respectful and collaborative

## Code Style Guidelines

### Dart/Flutter Code

- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable and function names
- Keep functions focused and small
- Add comments for complex logic
- Use `const` constructors for widgets
- Prefer `final` over `var`

Example:
```dart
class ShakeDetector {
  // Use meaningful names
  final ShakeCallback onShake;
  final double threshold;
  
  // Keep methods focused
  void start() {
    // Implementation
  }
  
  // Add comments for complex logic
  double calculateGForce(double x, double y, double z) {
    // Normalize accelerometer values to G-force
    final gX = x / 9.8;
    final gY = y / 9.8;
    final gZ = z / 9.8;
    return sqrt(gX * gX + gY * gY + gZ * gZ);
  }
}
```

### File Organization

```
lib/
├── main.dart              # App entry point and main UI
├── shake_detector.dart    # Shake detection logic
└── [feature].dart         # Feature-specific code

test/
├── widget_test.dart       # Widget tests
└── [feature]_test.dart    # Feature-specific tests
```

### Comments

- Use `///` for public API documentation
- Use `//` for implementation comments
- Avoid obvious comments
- Keep comments up-to-date with code

```dart
/// Detects shake gestures on the device.
/// 
/// Listens to accelerometer events and triggers
/// a callback when shake motion is detected above
/// the specified threshold.
class ShakeDetector {
  // ...
}
```

## Testing Guidelines

- Write tests for new features
- Maintain or improve code coverage
- Test edge cases
- Use descriptive test names
- Keep tests focused and independent

Example:
```dart
testWidgets('Shake detection toggle disables feature', 
    (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  
  // Find and tap the toggle
  final switches = find.byType(Switch);
  await tester.tap(switches.first);
  await tester.pumpAndSettle();
  
  // Verify the state changed
  expect(find.text('Shake Detection OFF'), findsOneWidget);
});
```

## Documentation

- Keep README.md up-to-date
- Document API changes
- Add examples for new features
- Update CHANGELOG.md
- Write clear commit messages

## Development Workflow

1. Create a new branch
2. Make changes
3. Write/update tests
4. Run analysis and format
5. Commit with clear messages
6. Push and create PR
7. Address review feedback
8. Merge when approved

## Release Process

Maintainers handle releases:
1. Update version in `pubspec.yaml`
2. Update `CHANGELOG.md`
3. Create git tag
4. Build release artifacts
5. Publish to app stores

## Questions?

- Check existing issues/discussions
- Comment on relevant issues
- Open a discussion for non-bug topics
- Email: your.email@example.com

## License

By contributing, you agree your code will be licensed under the MIT License.

## Recognition

Contributors will be recognized in:
- `CHANGELOG.md` for releases
- GitHub contribution graph
- Project README (maintainer's discretion)

---

Thank you for making ShakeLight better! 🚀

