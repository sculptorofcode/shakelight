import 'package:flutter/material.dart';

/// Shake sensitivity slider configuration widget
class SensitivitySlider extends StatelessWidget {
  final double threshold;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  const SensitivitySlider({
    super.key,
    required this.threshold,
    required this.onChanged,
    required this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.tune, color: Colors.blueAccent),
                    SizedBox(width: 8),
                    Text(
                      "Shake Sensitivity",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Text(
                  threshold.toStringAsFixed(1),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.blueAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text("Low", style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: threshold,
                    min: 1.0,
                    max: 10.0,
                    divisions: 90,
                    label: threshold.toStringAsFixed(1),
                    onChanged: onChanged,
                    onChangeEnd: onChangeEnd,
                  ),
                ),
                const Text("High", style: TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "Lower = More sensitive (easier to trigger)\nHigher = Less sensitive (harder to trigger)",
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
