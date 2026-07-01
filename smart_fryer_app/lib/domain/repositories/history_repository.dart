import '../entities/process_run.dart';

abstract class HistoryRepository {
  Future<List<ProcessRun>> getProcessHistory();
  Future<ProcessRun> getProcessRunDetail(int sessionId);
}
