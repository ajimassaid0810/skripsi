import '../repositories/command_repository.dart';

class SendStartCommand {
  const SendStartCommand(this.repository);

  final CommandRepository repository;

  Future<void> call() => repository.sendStart();
}
