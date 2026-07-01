import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/command_remote_datasource.dart';
import '../../data/repositories/command_repository_impl.dart';
import '../../domain/repositories/command_repository.dart';
import '../../domain/usecases/send_emergency_stop_command.dart';
import '../../domain/usecases/send_enter_standby_command.dart';
import '../../domain/usecases/send_finish_confirm_command.dart';
import '../../domain/usecases/send_initialize_command.dart';
import '../../domain/usecases/send_start_command.dart';
import 'settings_provider.dart';

final commandRemoteDatasourceProvider = Provider<CommandRemoteDatasource>((ref) {
  return CommandRemoteDatasourceImpl(
    dio: ref.watch(dioProvider),
    settings: () => ref.read(appSettingsProvider),
  );
});

final commandRepositoryProvider = Provider<CommandRepository>((ref) {
  return CommandRepositoryImpl(ref.watch(commandRemoteDatasourceProvider));
});

class CommandNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> initialize() => _run(
        SendInitializeCommand(ref.read(commandRepositoryProvider)).call,
      );

  Future<void> start() => _run(
        SendStartCommand(ref.read(commandRepositoryProvider)).call,
      );

  Future<void> finishConfirm() => _run(
        SendFinishConfirmCommand(ref.read(commandRepositoryProvider)).call,
      );

  Future<void> enterStandby() => _run(
        SendEnterStandbyCommand(ref.read(commandRepositoryProvider)).call,
      );

  Future<void> emergencyStop() => _run(
        SendEmergencyStopCommand(ref.read(commandRepositoryProvider)).call,
      );

  Future<void> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
  }
}

final commandProvider = AsyncNotifierProvider<CommandNotifier, void>(
  CommandNotifier.new,
);
