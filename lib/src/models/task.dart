import 'dart:math';
import 'priority.dart';

enum TaskStatus { pending, inProgress, done, cancelled }

class Task implements Comparable<Task> {
  final String id;
  final String title;
  final String description;
  final Priority priority;
  final TaskStatus status;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = Priority.normal,
    this.status = TaskStatus.pending,
    this.tags = const [],
    required this.createdAt,
    this.dueDate,
    this.completedAt,
  });

  static String _generateId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rng = Random();
    return List.generate(8, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  factory Task.create({
    required String title,
    String description = '',
    Priority priority = Priority.normal,
    List<String> tags = const [],
    DateTime? dueDate,
  }) {
    return Task(
      id: _generateId(),
      title: title,
      description: description,
      priority: priority,
      tags: List.unmodifiable(tags),
      createdAt: DateTime.now(),
      dueDate: dueDate,
    );
  }

  Task copyWith({
    String? title,
    String? description,
    Priority? priority,
    TaskStatus? status,
    List<String>? tags,
    DateTime? dueDate,
    DateTime? completedAt,
    bool clearDueDate = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      tags: tags ?? this.tags,
      createdAt: createdAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      completedAt: completedAt ?? this.completedAt,
    );
  }

  bool get isOverdue {
    if (dueDate == null) return false;
    if (status == TaskStatus.done || status == TaskStatus.cancelled) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  bool get isActive =>
      status == TaskStatus.pending || status == TaskStatus.inProgress;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'priority': priority.name,
        'status': status.name,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: (json['description'] as String?) ?? '',
      priority: Priority.fromString((json['priority'] as String?) ?? 'normal'),
      status: TaskStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      tags: List<String>.from((json['tags'] as List?) ?? []),
      createdAt: DateTime.parse(json['createdAt'] as String),
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  @override
  int compareTo(Task other) {
    final pc = priority.compareTo(other.priority);
    if (pc != 0) return pc;
    return createdAt.compareTo(other.createdAt);
  }

  @override
  bool operator ==(Object other) => other is Task && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Task($id: "$title" [$priority] $status)';
}
