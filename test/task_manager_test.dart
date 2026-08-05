import 'package:task_manager/src/exceptions/task_exceptions.dart';
import 'package:task_manager/src/models/priority.dart';
import 'package:task_manager/src/models/task.dart';
import 'package:task_manager/src/repositories/task_repository.dart';
import 'package:test/test.dart';

void main() {
  // ─── Task model ───────────────────────────────────────────────────────────
  group('Task model', () {
    test('creates task with correct defaults', () {
      final task = Task(id: '1', title: 'Test', priority: Priority.medium);
      expect(task.isDone, false);
      expect(task.priority, Priority.medium);
      expect(task.deadline, isNull);
    });

    test('markDone sets isDone to true', () {
      final task = Task(id: '1', title: 'Test', priority: Priority.low);
      task.markDone();
      expect(task.isDone, true);
    });

    test('toJson / fromJson round-trip', () {
      final task = Task(
        id: '42',
        title: 'Round trip',
        priority: Priority.high,
        deadline: DateTime(2025, 12, 31),
      );
      final restored = Task.fromJson(task.toJson());
      expect(restored.id, task.id);
      expect(restored.title, task.title);
      expect(restored.priority, task.priority);
      expect(restored.isDone, task.isDone);
    });
  });

  // ─── UrgentTask ───────────────────────────────────────────────────────────
  group('UrgentTask', () {
    test('is a subtype of Task and holds reason', () {
      final urgent = UrgentTask(
        id: '2',
        title: 'Fix prod bug',
        priority: Priority.high,
        deadline: DateTime.now().add(const Duration(hours: 2)),
        reason: 'Production is down',
      );
      expect(urgent, isA<Task>());
      expect(urgent.reason, 'Production is down');
    });

    test('toJson includes type "urgent"', () {
      final urgent = UrgentTask(
        id: '3',
        title: 'Urgent',
        priority: Priority.high,
        deadline: DateTime.now(),
        reason: 'Critical',
      );
      expect(urgent.toJson()['type'], 'urgent');
    });

    test('fromJson restores UrgentTask correctly', () {
      final urgent = UrgentTask(
        id: '4',
        title: 'Restore me',
        priority: Priority.high,
        deadline: DateTime(2026, 1, 1),
        reason: 'Test reason',
      );
      final restored = UrgentTask.fromJson(urgent.toJson());
      expect(restored.reason, urgent.reason);
      expect(restored.deadline, urgent.deadline);
    });
  });

  // ─── Priority ─────────────────────────────────────────────────────────────
  group('Priority', () {
    test('fromString parses valid values', () {
      expect(PriorityExtension.fromString('high'), Priority.high);
      expect(PriorityExtension.fromString('medium'), Priority.medium);
      expect(PriorityExtension.fromString('low'), Priority.low);
    });

    test('fromString throws on invalid value', () {
      expect(
        () => PriorityExtension.fromString('critical'),
        throwsArgumentError,
      );
    });

    test('weights are ordered high > medium > low', () {
      expect(Priority.high.weight, greaterThan(Priority.medium.weight));
      expect(Priority.medium.weight, greaterThan(Priority.low.weight));
    });
  });

  // ─── TaskRepository ───────────────────────────────────────────────────────
  group('TaskRepository', () {
    late TaskRepository repo;

    setUp(() {
      repo = TaskRepository(
        filePath:
            '/tmp/test_tasks_${DateTime.now().millisecondsSinceEpoch}.json',
      );
    });

    test('add and retrieve task', () async {
      final task = Task(id: '10', title: 'Test task', priority: Priority.low);
      await repo.add(task);
      final all = await repo.getAll();
      expect(all.length, 1);
      expect(all.first.title, 'Test task');
    });

    test('throws DuplicateTaskException on duplicate id', () async {
      final task = Task(id: '11', title: 'Original', priority: Priority.low);
      await repo.add(task);
      expect(
        () => repo.add(Task(id: '11', title: 'Dupe', priority: Priority.low)),
        throwsA(isA<DuplicateTaskException>()),
      );
    });

    test('delete removes task', () async {
      final task =
          Task(id: '12', title: 'To delete', priority: Priority.medium);
      await repo.add(task);
      await repo.delete('12');
      final all = await repo.getAll();
      expect(all.isEmpty, true);
    });

    test('throws TaskNotFoundException when deleting unknown id', () {
      expect(
        () => repo.delete('999'),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('sortedByPriority returns high before low', () async {
      await repo.add(Task(id: '20', title: 'Low task', priority: Priority.low));
      await repo
          .add(Task(id: '21', title: 'High task', priority: Priority.high));
      final sorted = repo.sortedByPriority();
      expect(sorted.first.priority, Priority.high);
    });

    test('update marks task as done persistently', () async {
      final task = Task(id: '30', title: 'Mark me', priority: Priority.medium);
      await repo.add(task);
      task.markDone();
      await repo.update(task);
      final found = await repo.getById('30');
      expect(found?.isDone, true);
    });

    test('sortedByDeadline puts null deadlines last', () async {
      await repo.add(Task(
        id: '40',
        title: 'No deadline',
        priority: Priority.low,
      ));
      await repo.add(Task(
        id: '41',
        title: 'Has deadline',
        priority: Priority.low,
        deadline: DateTime(2025, 6, 1),
      ));
      final sorted = repo.sortedByDeadline();
      expect(sorted.first.deadline, isNotNull);
      expect(sorted.last.deadline, isNull);
    });
  });
}
