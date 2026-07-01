import '../repositories/command_repository.dart';

class SendInitializeCommand {
  const SendInitializeCommand(this.repository);

  final CommandRepository repository;

  Future<void> call() => repository.sendInitialize();
}
