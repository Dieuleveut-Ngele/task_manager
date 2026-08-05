import 'dart:io';

import '../exceptions/task_exceptions.dart';
import '../models/priority.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';

class CliHandler {
  final TaskRepository repository;

  CliHandler(this.repository);

  Future<void> run(List<String> args) async {
    if (args.isEmpty) {
      _printHelp();
      return;
    }

    final command = args[0];

    try {
      switch (command) {
        case 'add':
          await _handleAdd(args.sublist(1));
          break;
        case 'list':
          await _handleList(args.sublist(1));
          break;
        case 'done':
          await _handleDone(args.sublist(1));
          break;
        case 'delete':
          await _handleDelete(args.sublist(1));
          break;
        case 'help':
          _printHelp();
          break;
        default:
          print('Unknown command: $command');
          _printHelp();
      }
    } on TaskNotFoundException catch (e) {
      print('Error: $e');
      exit(1);
    } on InvalidPriorityException catch (e) {
      print('Error: $e');
      exit(1);
    } on StorageException catch (e) {
      print('Error: $e');
      exit(1);
    }
  }

  Future<void> _handleAdd(List<String> args) async {
    if (args.isEmpty) {
      print(
          'Usage: add "<title>" [--priority low|medium|high] [--deadline YYYY-MM-DD] [--urgent "<reason>"]');
      return;
    }

    final title = args[0];
    var priority = Priority.medium;
    DateTime? deadline;
    String? urgentReason;

    for (var i = 1; i < args.length; i++) {
      switch (args[i]) {
        case '--priority':
          if (i + 1 < args.length) {
            try {
              priority = PriorityExtension.fromString(args[++i]);
            } catch (_) {
              throw InvalidPriorityException(args[i]);
            }
          }
          break;
        case '--deadline':
          if (i + 1 < args.length) {
            deadline = DateTime.tryParse(args[++i]);
          }
          break;
        case '--urgent':
          if (i + 1 < args.length) {
            urgentReason = args[++i];
          }
          break;
      }
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();

    Task task;
    if (urgentReason != null) {
      task = UrgentTask(
        id: id,
        title: title,
        priority: Priority.high,
        deadline: deadline ?? DateTime.now().add(const Duration(days: 1)),
        reason: urgentReason,
      );
    } else {
      task = Task(
        id: id,
        title: title,
        priority: priority,
        deadline: deadline,
      );
    }

    await repository.add(task);
    print('✅ Task added: ${task.title} [${task.priority.name}]');
  }

  Future<void> _handleList(List<String> args) async {
    final sortBy = args.isNotEmpty ? args[0] : '--priority';
    final List<Task> tasks;

    if (sortBy == '--deadline') {
      tasks = repository.sortedByDeadline();
    } else {
      tasks = repository.sortedByPriority();
    }

    if (tasks.isEmpty) {
      print('No tasks found.');
      return;
    }

    final label = sortBy == '--deadline' ? 'deadline' : 'priority';
    print('\n📋 Tasks (sorted by $label):\n');
    for (final task in tasks) {
      print('  $task');
    }
    print('');
  }

  Future<void> _handleDone(List<String> args) async {
    if (args.isEmpty) {
      print('Usage: done <task_id>');
      return;
    }

    final id = args[0];
    final task = await repository.getById(id);
    if (task == null) throw TaskNotFoundException(id);

    task.markDone();
    await repository.update(task);
    print('✅ Task marked as done: ${task.title}');
  }

  Future<void> _handleDelete(List<String> args) async {
    if (args.isEmpty) {
      print('Usage: delete <task_id>');
      return;
    }

    await repository.delete(args[0]);
    print('🗑️  Task deleted (id: ${args[0]})');
  }

  void _printHelp() {
    print('''
📝 Task Manager CLI

Commands:
  add "<title>" [--priority low|medium|high] [--deadline YYYY-MM-DD] [--urgent "<reason>"]
  list [--priority|--deadline]
  done <task_id>
  delete <task_id>
  help
    ''');
  }
}
