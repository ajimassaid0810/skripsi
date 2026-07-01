import 'package:flutter/material.dart';

class HeaterBadge extends StatelessWidget {
  const HeaterBadge({
    super.key,
    required this.status,
  });

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status.toUpperCase()) {
      'ON' => const Color(0xFFD84315),
      'HOLD' => const Color(0xFFF9A825),
      _ => const Color(0xFF546E7A),
    };

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Heater', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 12),
            Chip(
              label: Text(status),
              backgroundColor: color,
              labelStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
