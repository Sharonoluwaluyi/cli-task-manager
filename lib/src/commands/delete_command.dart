import '../models/task.dart';
import '../storage/task_repository.dart';
import 'command.dart';

class DeleteCommand extends Command {
  DeleteCommand(TaskRepository repository)
      : super(name: 'delete', description: 'Delete a task', repository: repository);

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

    await repository.delete(task.id);
    print('✓ Deleted: "${task.title}"');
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
    print('Usage: task delete <id|index>');
  }
}
