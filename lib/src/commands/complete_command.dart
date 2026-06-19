import '../models/task.dart';
import '../storage/task_repository.dart';
import 'command.dart';

class CompleteCommand extends Command {
  CompleteCommand(TaskRepository repository)
      : super(name: 'complete', description: 'Mark a task as done', repository: repository);

  @override
  Future<void> run(List<String> args) async {
    if (args.isEmpty) {
      printUsage();
      return;
    }

    final identifier = args.first;
    final task = await _resolve(identifier);

    if (task == null) {
      print('Error: task not found: $identifier');
      return;
    }
    if (task.status == TaskStatus.done) {
      print('Task "${task.title}" is already done.');
      return;
    }

    final updated = task.copyWith(
      status: TaskStatus.done,
      completedAt: DateTime.now(),
    );
    await repository.save(updated);
    print('✓ Marked done: "${updated.title}"');
  }

  Future<Task?> _resolve(String identifier) async {
    final all = await repository.getAll();

    final byId = all.where((t) => t.id == identifier).firstOrNull;
    if (byId != null) return byId;

    final index = int.tryParse(identifier);
    if (index != null && index >= 1 && index <= all.length) {
      return all[index - 1];
    }

    return null;
  }

  @override
  void printUsage() {
    print('Usage: task complete <id|index>');
  }
}
