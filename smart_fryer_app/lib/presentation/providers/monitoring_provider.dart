import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/ws_connection_status.dart';
import '../../data/datasources/realtime/fryer_ws_datasource.dart';
import '../../data/repositories/monitoring_repository_impl.dart';
import '../../domain/entities/monitoring_snapshot.dart';
import '../../domain/repositories/monitoring_repository.dart';
import '../../domain/usecases/watch_monitoring_snapshot.dart';
import 'settings_provider.dart';

final fryerWsDatasourceProvider = Provider<FryerWsDatasource>((ref) {
  final datasource = FryerWsDatasource(
    settings: () => ref.read(appSettingsProvider),
  );

  ref.listen(appSettingsProvider, (previous, next) {
    if (previous?.wsUrl != next.wsUrl) {
      datasource.reconnect();
    }
  });

  ref.onDispose(datasource.dispose);
  return datasource;
});

final monitoringRepositoryProvider = Provider<MonitoringRepository>((ref) {
  return MonitoringRepositoryImpl(ref.watch(fryerWsDatasourceProvider));
});

final watchMonitoringSnapshotProvider = Provider<WatchMonitoringSnapshot>((
  ref,
) {
  return WatchMonitoringSnapshot(ref.watch(monitoringRepositoryProvider));
});

final monitoringSnapshotProvider =
    StreamProvider.autoDispose<MonitoringSnapshot>((ref) {
      final repository = ref.watch(monitoringRepositoryProvider);
      repository.connect();
      ref.onDispose(repository.disconnect);
      return ref.watch(watchMonitoringSnapshotProvider).call();
    });

final wsStatusProvider = StreamProvider.autoDispose<WsConnectionStatus>((ref) {
  final repository = ref.watch(monitoringRepositoryProvider);
  repository.connect();
  ref.onDispose(repository.disconnect);
  return repository.watchStatus();
});
