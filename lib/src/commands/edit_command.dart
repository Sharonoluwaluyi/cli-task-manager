import 'package:args/args.dart';
import '../models/priority.dart';
import '../models/task.dart';
import '../storage/task_repository.dart';
import 'command.dart';

class EditCommand extends Command {
  EditCommand(TaskRepository repository)
      : super(name: 'edit', description: 'Edit a task', repository: repository);

  @override
  Future<void> run(List<String> args) async {
    if (args.isEmpty) {
      printUsage();
      return;
    }

    final identifier = args.first;
    final rest = args.skip(1).toList();

    final parser = ArgParser()
      ..addOption('title', abbr: 't', help: 'New title')
      ..addOption('desc', abbr: 'd', help: 'New description')
      ..addOption('priority', abbr: 'p', help: 'New priority')
      ..addOption('status', abbr: 's', help: 'New status')
      ..addMultiOption('tags', abbr: 'g', help: 'Replace tags')
      ..addOption('due', help: 'New due date YYYY-MM-DD')
      ..addFlag('clear-due', defaultsTo: false, help: 'Clear the due date');

    try {
      final result = parser.parse(rest);
      final task = await _resolve(identifier);

      if (task == null) {
        print('Error: task not found: $identifier');
        return;
      }

      final newStatus = result['status'] != null
          ? TaskStatus.values.firstWhere(
              (s) => s.name.toLowerCase() == (result['status'] as String).toLowerCase(),
              orElse: () => task.status,
            )
          : null;

      final dueDate = result['due'] != null
          ? DateTime.tryParse(result['due'] as String)
          : null;

      final newTags = (result['tags'] as List).isNotEmpty
          ? (result['tags'] as List).cast<String>()
          : null;

      final updated = task.copyWith(
        title: result['title'] as String?,
        description: result['desc'] as String?,
        priority: result['priority'] != null
            ? Priority.fromString(result['priority'] as String)
            : null,
        status: newStatus,
        tags: newTags,
        dueDate: dueDate,
        clearDueDate: result['clear-due'] as bool,
        completedAt: newStatus == TaskStatus.done ? DateTime.now() : task.completedAt,
      );

      await repository.save(updated);
      print('✓ Task updated: "${updated.title}"');
    } on ArgParserException catch (e) {
      print('Error: ${e.message}');
      printUsage();
    }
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
    print('Usage: task edit <id|index> [options]');
    print('  -t, --title      New title');
    print('  -d, --desc       New description');
    print('  -p, --priority   New priority');
    print('  -s, --status     New status');
    print('  -g, --tags       Replace tags');
    print('      --due        New due date YYYY-MM-DD');
    print('      --clear-due  Remove due date');
  }
}
