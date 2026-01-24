import 'package:flutter/material.dart';

/// Information section displaying app state and tips
class InfoSection extends StatelessWidget {
  final String appState;
  final bool backgroundModeEnabled;

  const InfoSection({
    super.key,
    required this.appState,
    required this.backgroundModeEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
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
            "App State: $appState",
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 4),
          const Text(
            "Shake your device to toggle the torch",
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            "Background Mode: ${backgroundModeEnabled ? "✅ Enabled" : "❌ Disabled"}",
            style: TextStyle(
              fontSize: 12,
              color: backgroundModeEnabled ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}
