import '../models/task.dart';
import '../models/priority.dart';

typedef FilterPredicate = bool Function(Task task);

class TaskFilter {
  final FilterPredicate _predicate;

  const TaskFilter._(this._predicate);

  factory TaskFilter.all() => TaskFilter._((t) => true);

  factory TaskFilter.byStatus(String statusName) => TaskFilter._(
        (t) => t.status.name.toLowerCase() == statusName.toLowerCase(),
      );

  factory TaskFilter.byPriority(Priority priority) =>
      TaskFilter._((t) => t.priority == priority);

  factory TaskFilter.byTag(String tag) =>
      TaskFilter._((t) => t.tags.contains(tag));

  factory TaskFilter.overdue() => TaskFilter._((t) => t.isOverdue);

  factory TaskFilter.active() => TaskFilter._((t) => t.isActive);

  factory TaskFilter.search(String query) {
    final q = query.toLowerCase();
    return TaskFilter._(
      (t) =>
          t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q),
    );
  }

  factory TaskFilter.dueToday() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    return TaskFilter._(
      (t) =>
          t.dueDate != null &&
          t.dueDate!.isAfter(start) &&
          t.dueDate!.isBefore(end),
    );
  }

  TaskFilter and(TaskFilter other) =>
      TaskFilter._((t) => _predicate(t) && other._predicate(t));

  TaskFilter or(TaskFilter other) =>
      TaskFilter._((t) => _predicate(t) || other._predicate(t));

  TaskFilter not() => TaskFilter._((t) => !_predicate(t));

  bool test(Task task) => _predicate(task);

  List<Task> apply(List<Task> tasks) => tasks.where(_predicate).toList();
}
