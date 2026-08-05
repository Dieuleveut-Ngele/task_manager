import 'package:task_manager/src/cli/cli_handler.dart';
import 'package:task_manager/src/repositories/task_repository.dart';

Future<void> main(List<String> args) async {
  final repository = TaskRepository();
  await repository.load();

  final handler = CliHandler(repository);
  await handler.run(args);
}
