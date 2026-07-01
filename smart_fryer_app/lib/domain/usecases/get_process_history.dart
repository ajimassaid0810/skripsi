import '../entities/process_run.dart';
import '../repositories/history_repository.dart';

class GetProcessHistory {
  const GetProcessHistory(this.repository);

  final HistoryRepository repository;

  Future<List<ProcessRun>> call() => repository.getProcessHistory();
}
