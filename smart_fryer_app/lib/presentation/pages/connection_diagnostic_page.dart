import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/monitoring_provider.dart';
import 'device_detail_page.dart';

class ConnectionDiagnosticPage extends ConsumerWidget {
  const ConnectionDiagnosticPage({super.key});

  static const routeName = '/connection-diagnostic';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ws = ref.watch(wsStatusProvider).asData?.value;
    final snapshot = ref.watch(monitoringSnapshotProvider).asData?.value;

    return SharedToolPage(
      title: 'Connection Diagnostic',
      icon: Icons.cable_rounded,
      children: [
        _DiagLine(label: 'WebSocket', value: ws?.name.toUpperCase() ?? 'CONNECTING'),
        _DiagLine(label: 'ESP32 Online', value: snapshot?.onlineStatus ?? 'UNKNOWN'),
        _DiagLine(label: 'WiFi RSSI', value: '${snapshot?.wifiRssi ?? 0} dBm'),
        _DiagLine(label: 'Last Error', value: snapshot?.lastErrorCode ?? '-'),
      ],
    );
  }
}

class _DiagLine extends StatelessWidget {
  const _DiagLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: const Color(0x99121A28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(label, style: const TextStyle(color: Color(0xFF94A3B8))),
      trailing: Text(
        value,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
    );
  }
}
