import 'package:flutter/material.dart';

import 'device_detail_page.dart';

class MaintenanceModePage extends StatelessWidget {
  const MaintenanceModePage({super.key});

  static const routeName = '/maintenance-mode';

  @override
  Widget build(BuildContext context) {
    return const SharedToolPage(
      title: 'Maintenance Mode',
      icon: Icons.build_rounded,
      children: [
        ListTile(
          tileColor: Color(0x99121A28),
          leading: Icon(Icons.lock_rounded, color: Color(0xFF38BDF8)),
          title: Text('Service commands stay guarded by Laravel', style: TextStyle(color: Colors.white)),
          subtitle: Text('Use backend-authorized commands for actuator testing.', style: TextStyle(color: Color(0xFF94A3B8))),
        ),
      ],
    );
  }
}
