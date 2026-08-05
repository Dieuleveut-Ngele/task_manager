import 'dart:convert';
import 'dart:io';

import '../models/priority.dart';
import '../exceptions/task_exceptions.dart';
import '../interfaces/repository.dart';
import '../models/task.dart';

class TaskRepository implements Repository<Task> {
  final String _filePath;
  final List<Task> _tasks = [];

  TaskRepository({String filePath = 'tasks.json'}) : _filePath = filePath;

  Future<void> load() async {
    final file = File(_filePath);
    if (!await file.exists()) return;
    try {
      final content = await file.readAsString();
      final List<dynamic> jsonList = jsonDecode(content);
      _tasks.clear();
      for (final json in jsonList) {
        if (json['type'] == 'urgent') {
          _tasks.add(UrgentTask.fromJson(json));
        } else {
          _tasks.add(Task.fromJson(json));
        }
      }
    } catch (e) {
      throw StorageException('Failed to load tasks: $e');
    }
  }

  @override
  Future<void> save() async {
    try {
      final file = File(_filePath);
      final json = jsonEncode(_tasks.map((t) => t.toJson()).toList());
      await file.writeAsString(json);
    } catch (e) {
      throw StorageException('Failed to save tasks: $e');
    }
  }

  @override
  Future<List<Task>> getAll() async => List.unmodifiable(_tasks);

  @override
  Future<Task?> getById(String id) async {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> add(Task task) async {
    if (_tasks.any((t) => t.id == task.id)) {
      throw DuplicateTaskException(task.id);
    }
    _tasks.add(task);
    await save();
  }

  @override
  Future<void> update(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) throw TaskNotFoundException(task.id);
    _tasks[index] = task;
    await save();
  }

  @override
  Future<void> delete(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) throw TaskNotFoundException(id);
    _tasks.removeAt(index);
    await save();
  }

  List<Task> sortedByPriority() {
    final sorted = List<Task>.from(_tasks);
    sorted.sort((a, b) => b.priority.weight.compareTo(a.priority.weight));
    return sorted;
  }

  List<Task> sortedByDeadline() {
    final sorted = List<Task>.from(_tasks);
    sorted.sort((a, b) {
      if (a.deadline == null && b.deadline == null) return 0;
      if (a.deadline == null) return 1;
      if (b.deadline == null) return -1;
      return a.deadline!.compareTo(b.deadline!);
    });
    return sorted;
  }
}
