import '../entities/monitoring_snapshot.dart';
import '../repositories/monitoring_repository.dart';

class WatchMonitoringSnapshot {
  const WatchMonitoringSnapshot(this.repository);

  final MonitoringRepository repository;

  Stream<MonitoringSnapshot> call() => repository.watchSnapshot();
}
