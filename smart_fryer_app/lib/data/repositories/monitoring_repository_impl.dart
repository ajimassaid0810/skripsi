import '../../core/network/ws_connection_status.dart';
import '../../domain/entities/monitoring_snapshot.dart';
import '../../domain/repositories/monitoring_repository.dart';
import '../datasources/realtime/fryer_ws_datasource.dart';

class MonitoringRepositoryImpl implements MonitoringRepository {
  const MonitoringRepositoryImpl(this.datasource);

  final FryerWsDatasource datasource;

  @override
  void connect() => datasource.connect();

  @override
  void disconnect() => datasource.disconnect();

  @override
  Stream<MonitoringSnapshot> watchSnapshot() => datasource.snapshotStream;

  @override
  Stream<WsConnectionStatus> watchStatus() => datasource.statusStream;
}
