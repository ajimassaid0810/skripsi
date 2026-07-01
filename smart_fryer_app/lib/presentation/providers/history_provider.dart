import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/history_remote_datasource.dart';
import '../../data/repositories/history_repository_impl.dart';
import '../../domain/entities/process_run.dart';
import '../../domain/repositories/history_repository.dart';
import '../../domain/usecases/get_process_history.dart';
import 'settings_provider.dart';

final historyRemoteDatasourceProvider = Provider<HistoryRemoteDatasource>((ref) {
  return HistoryRemoteDatasourceImpl(
    dio: ref.watch(dioProvider),
    settings: () => ref.read(appSettingsProvider),
  );
});

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepositoryImpl(ref.watch(historyRemoteDatasourceProvider));
});

final historyProvider = FutureProvider<List<ProcessRun>>((ref) {
  return GetProcessHistory(ref.watch(historyRepositoryProvider)).call();
});

final historyDetailProvider = FutureProvider.family<ProcessRun, int>((ref, id) {
  return ref.watch(historyRepositoryProvider).getProcessRunDetail(id);
});
