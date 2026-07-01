import 'package:flutter/material.dart';

class OnlineBadge extends StatelessWidget {
  const OnlineBadge({
    super.key,
    required this.onlineStatus,
    required this.wifiRssi,
  });

  final String onlineStatus;
  final int wifiRssi;

  @override
  Widget build(BuildContext context) {
    final isOnline = onlineStatus.toUpperCase() == 'ONLINE';

    return Chip(
      avatar: Icon(
        Icons.wifi,
        size: 18,
        color: isOnline ? Colors.green.shade800 : Colors.red.shade700,
      ),
      label: Text('$onlineStatus • RSSI $wifiRssi'),
      backgroundColor:
          isOnline ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
    );
  }
}
