import '../repositories/command_repository.dart';

class SendEnterStandbyCommand {
  const SendEnterStandbyCommand(this.repository);

  final CommandRepository repository;

  Future<void> call() => repository.sendEnterStandby();
}
