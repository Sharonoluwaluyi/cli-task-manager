import 'dart:io';
import 'package:cli_task_manager/cli_task_manager.dart';

void printHelp() {
  const bold = '\x1B[1m';
  const cyan = '\x1B[36m';
  const reset = '\x1B[0m';

  print('$bold${cyan}task$reset — CLI Task Manager\n');
  print('${bold}Usage:$reset task <command> [options]\n');
  print('${bold}Commands:$reset');
  print('  add       Add a new task');
  print('  list      List tasks with filters and sorting');
  print('  complete  Mark a task as done');
  print('  edit      Edit task fields');
  print('  delete    Delete a task');
  print('  help      Show this help\n');
  print('Run: task <command> --help for command usage');
}

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.first == 'help' || args.first == '--help') {
    printHelp();
    exit(0);
  }

  final storage = JsonFileStorage();

  final commands = <String, Command>{
    'add': AddCommand(storage),
    'list': ListCommand(storage),
    'complete': CompleteCommand(storage),
    'edit': EditCommand(storage),
    'delete': DeleteCommand(storage),
  };

  final commandName = args.first;
  final command = commands[commandName];

  if (command == null) {
    print('Unknown command: $commandName');
    print('Run: task help');
    exit(1);
  }

  try {
    await command.run(args.skip(1).toList());
  } catch (e, st) {
    stderr.writeln('Error: $e');
    if (Platform.environment['DEBUG'] == '1') {
      stderr.writeln(st);
    }
    exit(1);
  }
}
