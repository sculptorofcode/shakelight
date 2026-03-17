/// Model representing a shake detection event with torch state
class ShakeEvent {
  final DateTime timestamp;
  final bool torchOn;
  final double gForce;
  final int shakeCount;

  ShakeEvent({
    required this.timestamp,
    required this.torchOn,
    required this.gForce,
    required this.shakeCount,
  });

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.millisecondsSinceEpoch,
    'torchOn': torchOn,
    'gForce': gForce,
    'shakeCount': shakeCount,
  };

  /// Create from JSON
  factory ShakeEvent.fromJson(Map<String, dynamic> json) => ShakeEvent(
    timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
    torchOn: json['torchOn'],
    gForce: json['gForce'],
    shakeCount: json['shakeCount'],
  );

  /// Format timestamp for display
  String get formattedTime {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final second = timestamp.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }

  /// Format date for display
  String get formattedDate {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[timestamp.month - 1]} ${timestamp.day}';
  }

  @override
  String toString() =>
      'ShakeEvent(time: $formattedTime, torch: ${torchOn ? "ON" : "OFF"}, g-force: ${gForce.toStringAsFixed(2)})';
}
