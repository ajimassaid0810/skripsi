import '../../domain/entities/process_run.dart';
import '../../domain/repositories/history_repository.dart';
import '../datasources/remote/history_remote_datasource.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  const HistoryRepositoryImpl(this.datasource);

  final HistoryRemoteDatasource datasource;

  @override
  Future<List<ProcessRun>> getProcessHistory() async {
    final runs = await datasource.getHistory();
    return runs.map((run) => run.toEntity()).toList();
  }

  @override
  Future<ProcessRun> getProcessRunDetail(int sessionId) async {
    final detail = await datasource.getHistoryDetail(sessionId);
    return detail.toEntity();
  }
}
