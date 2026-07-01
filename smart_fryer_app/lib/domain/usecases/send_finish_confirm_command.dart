import '../repositories/command_repository.dart';

class SendFinishConfirmCommand {
  const SendFinishConfirmCommand(this.repository);

  final CommandRepository repository;

  Future<void> call() => repository.sendFinishConfirm();
}
