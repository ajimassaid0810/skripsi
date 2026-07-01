import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/monitoring_provider.dart';

class DeviceDetailPage extends ConsumerWidget {
  const DeviceDetailPage({super.key});

  static const routeName = '/device-detail';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(monitoringSnapshotProvider).asData?.value;

    return _ToolPage(
      title: 'Device Detail',
      icon: Icons.memory_rounded,
      children: [
        _InfoRow(label: 'Device', value: snapshot?.deviceCode ?? 'Unknown'),
        _InfoRow(label: 'State', value: snapshot?.currentState ?? 'No data'),
        _InfoRow(
          label: 'Oil Status',
          value: snapshot?.operatorHeadline ?? '--',
        ),
        _InfoRow(label: 'Heater', value: snapshot?.heaterStatus ?? '--'),
        _InfoRow(
          label: 'Motor',
          value: snapshot == null
              ? '--'
              : '${snapshot.motorPositionLabel} (${snapshot.motorDegree} deg)',
        ),
        _InfoRow(label: 'Uptime', value: '${snapshot?.uptimeSeconds ?? 0}s'),
      ],
    );
  }
}

class _ToolPage extends StatelessWidget {
  const _ToolPage({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1220),
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Icon(icon, color: const Color(0xFF38BDF8), size: 44),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x99121A28),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x2638BDF8)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class SharedToolPage extends _ToolPage {
  const SharedToolPage({
    super.key,
    required super.title,
    required super.icon,
    required super.children,
  });
}
