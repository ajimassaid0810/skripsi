import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/temperature_history_provider.dart';
import 'device_detail_page.dart';

class TemperatureHistoryPage extends ConsumerWidget {
  const TemperatureHistoryPage({super.key});

  static const routeName = '/temperature-history';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(temperatureHistoryProvider);

    return SharedToolPage(
      title: 'Temperature History',
      icon: Icons.show_chart_rounded,
      children: [
        Text(
          '${history.length} realtime samples retained',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),
        for (final item in history.reversed.take(40))
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0x99121A28),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')}:${item.timestamp.second.toString().padLeft(2, '0')}',
                    style: const TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
                Text(
                  '${item.temperature.toStringAsFixed(1)} C',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
