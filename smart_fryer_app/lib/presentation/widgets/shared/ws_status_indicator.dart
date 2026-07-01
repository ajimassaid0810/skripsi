import 'package:flutter/material.dart';

import '../../../core/network/ws_connection_status.dart';

class WsStatusIndicator extends StatelessWidget {
  const WsStatusIndicator({
    super.key,
    required this.status,
    this.stale = false,
  });

  final WsConnectionStatus status;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      WsConnectionStatus.connected => Colors.green,
      WsConnectionStatus.connecting => Colors.orange,
      WsConnectionStatus.disconnected => Colors.red,
      WsConnectionStatus.error => Colors.red,
    };

    final text = switch (status) {
      WsConnectionStatus.connected => stale
          ? 'Terhubung - data terakhir ditahan'
          : 'Terhubung ke perangkat',
      WsConnectionStatus.connecting => 'Menghubungkan ke perangkat',
      WsConnectionStatus.disconnected => 'Tidak terhubung ke perangkat',
      WsConnectionStatus.error => 'Tidak terhubung ke perangkat',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
