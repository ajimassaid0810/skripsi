import '../../domain/repositories/command_repository.dart';
import '../datasources/remote/command_remote_datasource.dart';

class CommandRepositoryImpl implements CommandRepository {
  const CommandRepositoryImpl(this.datasource);

  final CommandRemoteDatasource datasource;

  @override
  Future<void> sendEmergencyStop() => datasource.sendEmergencyStop();

  @override
  Future<void> sendEnterStandby() => datasource.sendEnterStandby();

  @override
  Future<void> sendFinishConfirm() => datasource.sendFinishConfirm();

  @override
  Future<void> sendInitialize() => datasource.sendInitialize();

  @override
  Future<void> sendSetMotorDegree(int degree) =>
      datasource.sendSetMotorDegree(degree);

  @override
  Future<void> sendStart() => datasource.sendStart();
}
