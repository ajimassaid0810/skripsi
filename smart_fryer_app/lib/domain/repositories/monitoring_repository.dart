import '../../core/network/ws_connection_status.dart';
import '../entities/monitoring_snapshot.dart';

abstract class MonitoringRepository {
  Stream<MonitoringSnapshot> watchSnapshot();
  Stream<WsConnectionStatus> watchStatus();
  void connect();
  void disconnect();
}
