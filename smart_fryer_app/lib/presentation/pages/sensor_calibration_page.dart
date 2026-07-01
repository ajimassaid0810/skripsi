import 'package:flutter/material.dart';

import 'device_detail_page.dart';

class SensorCalibrationPage extends StatelessWidget {
  const SensorCalibrationPage({super.key});

  static const routeName = '/sensor-calibration';

  @override
  Widget build(BuildContext context) {
    return const SharedToolPage(
      title: 'Sensor Calibration',
      icon: Icons.thermostat_auto_rounded,
      children: [
        ListTile(
          tileColor: Color(0x99121A28),
          leading: Icon(Icons.thermostat_rounded, color: Color(0xFF38BDF8)),
          title: Text('MAX6675 live calibration view', style: TextStyle(color: Colors.white)),
          subtitle: Text('Calibration controls can be wired after firmware offset support is added.', style: TextStyle(color: Color(0xFF94A3B8))),
        ),
      ],
    );
  }
}
