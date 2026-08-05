class TaskNotFoundException implements Exception {
  final String id;
  TaskNotFoundException(this.id);

  @override
  String toString() => 'TaskNotFoundException: No task found with id "$id"';
}

class DuplicateTaskException implements Exception {
  final String id;
  DuplicateTaskException(this.id);

  @override
  String toString() =>
      'DuplicateTaskException: Task with id "$id" already exists';
}

class InvalidPriorityException implements Exception {
  final String value;
  InvalidPriorityException(this.value);

  @override
  String toString() =>
      'InvalidPriorityException: "$value" is not valid. Use: low, medium, high';
}

class StorageException implements Exception {
  final String message;
  StorageException(this.message);

  @override
  String toString() => 'StorageException: $message';
}
