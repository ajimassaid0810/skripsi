import '../repositories/command_repository.dart';

class SendEmergencyStopCommand {
  const SendEmergencyStopCommand(this.repository);

  final CommandRepository repository;

  Future<void> call() => repository.sendEmergencyStop();
}
