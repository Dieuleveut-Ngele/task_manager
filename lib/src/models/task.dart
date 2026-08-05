import 'priority.dart';

abstract class BaseTask {
  String get id;
  String get title;
  Priority get priority;
  bool get isDone;
  void markDone();
  Map<String, dynamic> toJson();
}

class Task implements BaseTask {
  @override
  final String id;
  @override
  final String title;
  @override
  final Priority priority;
  @override
  bool isDone;
  final DateTime? deadline;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.isDone = false,
    this.deadline,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  @override
  void markDone() => isDone = true;

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.name,
        'isDone': isDone,
        'deadline': deadline?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'type': 'task',
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      priority: PriorityExtension.fromString(json['priority']),
      isDone: json['isDone'] ?? false,
      deadline:
          json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  @override
  String toString() {
    final status = isDone ? '✓' : '○';
    final dl = deadline != null
        ? ' | due: ${deadline!.toLocal().toString().split(' ')[0]}'
        : '';
    return '[$status] [${priority.name.toUpperCase()}] $title$dl (id: $id)';
  }
}

class UrgentTask extends Task {
  final String reason;

  UrgentTask({
    required super.id,
    required super.title,
    required super.priority,
    required super.deadline,
    required this.reason,
    super.isDone,
    super.createdAt,
  });

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'reason': reason,
        'type': 'urgent',
      };

  factory UrgentTask.fromJson(Map<String, dynamic> json) {
    return UrgentTask(
      id: json['id'],
      title: json['title'],
      priority: PriorityExtension.fromString(json['priority']),
      isDone: json['isDone'] ?? false,
      deadline: DateTime.parse(json['deadline']),
      reason: json['reason'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  @override
  String toString() {
    return '${super.toString()} URGENT: $reason';
  }
}
