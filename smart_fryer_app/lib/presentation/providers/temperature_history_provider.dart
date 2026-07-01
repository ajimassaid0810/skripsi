import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/monitoring_snapshot.dart';
import 'monitoring_provider.dart';

class TemperatureReading {
  const TemperatureReading({
    required this.timestamp,
    required this.temperature,
    required this.targetTemperature,
  });

  final DateTime timestamp;
  final double temperature;
  final double targetTemperature;
}

class TemperatureHistoryNotifier
    extends StateNotifier<List<TemperatureReading>> {
  TemperatureHistoryNotifier() : super(const []);

  void add(MonitoringSnapshot snapshot) {
    if (snapshot.currentTemperature <= -100) return;

    final cutoff = DateTime.now().subtract(const Duration(minutes: 10));
    final next = [
      ...state.where((item) => item.timestamp.isAfter(cutoff)),
      TemperatureReading(
        timestamp: DateTime.now(),
        temperature: snapshot.currentTemperature,
        targetTemperature: snapshot.targetTemperature,
      ),
    ];

    state = next.length > 180 ? next.sublist(next.length - 180) : next;
  }

  void clear() => state = const [];
}

final temperatureHistoryProvider =
    StateNotifierProvider.autoDispose<
      TemperatureHistoryNotifier,
      List<TemperatureReading>
    >((ref) {
      final notifier = TemperatureHistoryNotifier();

      ref.listen(monitoringSnapshotProvider, (previous, next) {
        final snapshot = next.asData?.value;
        if (snapshot != null) notifier.add(snapshot);
      });

      return notifier;
    });
