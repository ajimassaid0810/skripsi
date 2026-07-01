import 'package:flutter/material.dart';

class TemperatureTile extends StatelessWidget {
  const TemperatureTile({
    super.key,
    required this.label,
    required this.value,
    this.warning = false,
  });

  final String label;
  final double value;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: warning ? const Color(0xFFFFF3E0) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: warning ? const Color(0xFFEF6C00) : const Color(0xFFE6DED5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(
              '${value.toStringAsFixed(1)} °C',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
