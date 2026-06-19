import 'package:args/args.dart';
import '../display/table_renderer.dart';
import '../filters/task_filter.dart';
import '../models/priority.dart';
import '../models/task.dart';
import '../queue/priority_queue.dart';
import '../storage/task_repository.dart';
import 'command.dart';

class ListCommand extends Command {
  ListCommand(TaskRepository repository)
      : super(name: 'list', description: 'List tasks with optional filters', repository: repository);

  @override
  Future<void> run(List<String> args) async {
    final parser = ArgParser()
      ..addOption('status', help: 'Filter by status')
      ..addOption('priority', abbr: 'p', help: 'Filter by priority')
      ..addOption('tag', abbr: 'g', help: 'Filter by tag')
      ..addOption('sort', abbr: 's', defaultsTo: 'priority', help: 'Sort by: priority|created|due|status')
      ..addOption('search', help: 'Search title/description')
      ..addFlag('overdue', defaultsTo: false, help: 'Show only overdue tasks')
      ..addFlag('active', defaultsTo: false, help: 'Show only active tasks');

    try {
      final result = parser.parse(args);
      var tasks = await repository.getAll();

      var filter = TaskFilter.all();

      if (result['status'] != null) {
        filter = filter.and(TaskFilter.byStatus(result['status'] as String));
      }
      if (result['priority'] != null) {
        final p = Priority.fromString(result['priority'] as String);
        filter = filter.and(TaskFilter.byPriority(p));
      }
      if (result['tag'] != null) {
        filter = filter.and(TaskFilter.byTag(result['tag'] as String));
      }
      if (result['overdue'] as bool) {
        filter = filter.and(TaskFilter.overdue());
      }
      if (result['active'] as bool) {
        filter = filter.and(TaskFilter.active());
      }
      if (result['search'] != null) {
        filter = filter.and(TaskFilter.search(result['search'] as String));
      }

      tasks = filter.apply(tasks);
      tasks = _sort(tasks, result['sort'] as String);

      TableRenderer.render(tasks);
    } on ArgParserException catch (e) {
      print('Error: ${e.message}');
      printUsage();
    }
  }

  List<Task> _sort(List<Task> tasks, String sortBy) {
    switch (sortBy) {
      case 'priority':
        final pq = PriorityQueue<Task>((a, b) => a.compareTo(b));
        pq.pushAll(tasks);
        return pq.drainSorted();
      case 'created':
        return [...tasks]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case 'due':
        return [...tasks]..sort((a, b) {
            if (a.dueDate == null && b.dueDate == null) return 0;
            if (a.dueDate == null) return 1;
            if (b.dueDate == null) return -1;
            return a.dueDate!.compareTo(b.dueDate!);
          });
      case 'status':
        return [...tasks]..sort((a, b) => a.status.index.compareTo(b.status.index));
      default:
        return tasks;
    }
  }

  @override
  void printUsage() {
    print('Usage: task list [options]');
    print('  --status    Filter: pending|inProgress|done|cancelled');
    print('  --priority  Filter: critical|high|normal|low');
    print('  --tag       Filter by tag name');
    print('  --sort      Sort: priority|created|due|status');
    print('  --search    Text search in title/description');
    print('  --overdue   Show only overdue tasks');
    print('  --active    Show only active tasks');
  }
}
