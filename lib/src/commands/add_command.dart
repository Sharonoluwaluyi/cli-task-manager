import 'package:args/args.dart';
import '../models/priority.dart';
import '../models/task.dart';
import '../storage/task_repository.dart';
import 'command.dart';

class AddCommand extends Command {
  AddCommand(TaskRepository repository)
      : super(name: 'add', description: 'Add a new task', repository: repository);

  @override
  Future<void> run(List<String> args) async {
    final parser = ArgParser()
      ..addOption('title', abbr: 't', mandatory: true, help: 'Task title')
      ..addOption('desc', abbr: 'd', defaultsTo: '', help: 'Description')
      ..addOption('priority',
          abbr: 'p', defaultsTo: 'normal', help: 'Priority: critical|high|normal|low')
      ..addMultiOption('tags', abbr: 'g', help: 'Tags (repeatable)')
      ..addOption('due', help: 'Due date (YYYY-MM-DD)');

    try {
      final result = parser.parse(args);
      final dueDate = result['due'] != null
          ? DateTime.tryParse(result['due'] as String)
          : null;

      final task = Task.create(
        title: result['title'] as String,
        description: result['desc'] as String,
        priority: Priority.fromString(result['priority'] as String),
        tags: (result['tags'] as List).cast<String>(),
        dueDate: dueDate,
      );

      await repository.save(task);
      print('✓ Task added: ${task.id} — "${task.title}"');
    } on ArgParserException catch (e) {
      print('Error: ${e.message}');
      printUsage();
    }
  }

  @override
  void printUsage() {
    print('Usage: task add --title <title> [options]');
    print('  -t, --title     Task title (required)');
    print('  -d, --desc      Description');
    print('  -p, --priority  critical|high|normal|low');
    print('  -g, --tags      Tags (can repeat)');
    print('      --due       Due date YYYY-MM-DD');
  }
}
