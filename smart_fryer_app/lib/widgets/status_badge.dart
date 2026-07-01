import 'package:flutter/material.dart';

/// Badge status warna untuk status sistem Smart Fryer.
class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final upper = status.toUpperCase();
    final (color, textColor) = _resolveColor(upper);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  (Color, Color) _resolveColor(String upper) {
    if (upper == 'READY') return (Colors.green, Colors.white);
    if (upper == 'INITIALIZING' || upper == 'PREHEATING') {
      return (const Color(0xFFFFC107), Colors.black87);
    }
    if (upper.contains('MEMANASKAN') || upper.contains('BELUM READY')) {
      return (const Color(0xFFFFC107), Colors.black87);
    }
    if (upper == 'MENGGORENG' || upper == 'COOKING') {
      return (Colors.blue, Colors.white);
    }
    if (upper == 'SELESAI' || upper == 'SELESAI DIKONFIRMASI' || upper == 'FINISHED') {
      return (Colors.green, Colors.white);
    }
    if (upper == 'MENUNGGU KONFIRMASI') {
      return (const Color(0xFFFFC107), Colors.black87);
    }
    if (upper == 'WAITING_CONFIRMATION') {
      return (const Color(0xFFFFC107), Colors.black87);
    }
    if (upper == 'STANDBY') return (Colors.green.shade700, Colors.white);
    if (upper == 'ERROR') return (Colors.red, Colors.white);
    if (upper.contains('BAHAYA')) return (Colors.red, Colors.white);
    if (upper.contains('SENSOR ERROR')) return (Colors.red, Colors.white);
    if (upper.contains('TERLALU PANAS')) return (Colors.orange, Colors.white);
    if (upper.contains('STOP') || upper == 'GAGAL') {
      return (Colors.grey.shade700, Colors.white);
    }
    return (Colors.grey.shade400, Colors.black87);
  }
}

/// Badge untuk status hasil penggorengan
class ResultStatusBadge extends StatelessWidget {
  final String status;

  const ResultStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      'baik' => (Colors.green, 'Baik'),
      'kurang_baik' => (const Color(0xFFFFC107), 'Kurang Baik'),
      'gosong' => (Colors.orange, 'Gosong'),
      'gagal' => (Colors.red, 'Gagal'),
      _ => (Colors.grey, status),
    };

    final textColor = (color == const Color(0xFFFFC107)) ? Colors.black87 : Colors.white;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
