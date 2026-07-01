import 'package:flutter/material.dart';

/// Data row untuk MonitoringCard
class InfoRow {
  final String label;
  final String? value;
  final Widget? valueWidget;

  const InfoRow({required this.label, this.value, this.valueWidget});
}

/// Card monitoring dengan baris info label-value.
class MonitoringCard extends StatelessWidget {
  final String title;
  final List<InfoRow> rows;
  final Widget? trailing;

  const MonitoringCard({
    super.key,
    required this.title,
    required this.rows,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Color(0xFF1A2035),
                  ),
                ),
                if (trailing != null) ...[
                  const Spacer(),
                  trailing!,
                ],
              ],
            ),
            const SizedBox(height: 12),
            ...rows.map(_buildRow),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(InfoRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              row.label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: row.valueWidget ??
                Text(
                  row.value ?? '—',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
          ),
        ],
      ),
    );
  }
}
