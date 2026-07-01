import 'package:flutter/material.dart';

/// Card suhu besar di dashboard.
class TemperatureCard extends StatelessWidget {
  final double? temperature;
  final String status;
  final bool isError;

  const TemperatureCard({
    super.key,
    required this.temperature,
    required this.status,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final tempText = isError
        ? 'ERROR'
        : temperature != null
            ? '${temperature!.toStringAsFixed(1)}°C'
            : '—';

    final upper = status.toUpperCase();
    final statusColor = _statusColor(upper);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withOpacity(0.4), width: 1.5),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              statusColor.withOpacity(0.05),
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.thermostat_outlined, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  'Suhu Minyak',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              tempText,
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: isError ? Colors.red : const Color(0xFF1A2035),
                height: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String upper) {
    if (upper == 'READY') return Colors.green;
    if (upper == 'INITIALIZING' || upper == 'PREHEATING') {
      return Colors.amber;
    }
    if (upper.contains('MEMANASKAN') || upper.contains('BELUM READY')) {
      return Colors.amber;
    }
    if (upper == 'MENGGORENG' || upper == 'COOKING') return Colors.blue;
    if (upper == 'SELESAI' || upper == 'SELESAI DIKONFIRMASI' || upper == 'FINISHED') {
      return Colors.green;
    }
    if (upper == 'MENUNGGU KONFIRMASI' || upper == 'WAITING_CONFIRMATION') {
      return Colors.amber;
    }
    if (upper == 'STANDBY') return Colors.green.shade700;
    if (upper == 'ERROR') return Colors.red;
    if (upper.contains('BAHAYA')) return Colors.red;
    if (upper.contains('SENSOR ERROR')) return Colors.red;
    if (upper.contains('TERLALU PANAS')) return Colors.orange;
    return Colors.grey;
  }
}
