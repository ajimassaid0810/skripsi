import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/monitoring_provider.dart';
import 'device_detail_page.dart';

class NotificationCenterPage extends ConsumerWidget {
  const NotificationCenterPage({super.key});

  static const routeName = '/notification-center';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(monitoringSnapshotProvider).asData?.value;
    final alerts = [
      if (snapshot?.isDangerZone ?? false) 'Overheat warning active',
      if (snapshot?.isWaitingConfirmation ?? false) 'Finish confirmation required',
      if ((snapshot?.lastErrorCode ?? '').isNotEmpty) snapshot!.lastErrorCode,
      if (snapshot == null) 'Waiting for ESP32 realtime data',
    ];

    return SharedToolPage(
      title: 'Notification Center',
      icon: Icons.notifications_active_rounded,
      children: [
        for (final alert in alerts)
          ListTile(
            tileColor: const Color(0x99121A28),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            leading: const Icon(Icons.warning_rounded, color: Color(0xFFF97316)),
            title: Text(alert, style: const TextStyle(color: Colors.white)),
          ),
        if (alerts.isEmpty)
          const ListTile(
            tileColor: Color(0x99121A28),
            leading: Icon(Icons.check_circle_rounded, color: Color(0xFF22C55E)),
            title: Text('No active alerts', style: TextStyle(color: Colors.white)),
          ),
      ],
    );
  }
}
