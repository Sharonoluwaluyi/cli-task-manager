import '../models/task.dart';
import 'formatter.dart';

const _reset = '\x1B[0m';
const _bold = '\x1B[1m';
const _cyan = '\x1B[36m';
const _dim = '\x1B[2m';

class TableRenderer {
  static void render(List<Task> tasks) {
    if (tasks.isEmpty) {
      print('${_dim}No tasks found.$_reset');
      return;
    }

    final header = [
      _col('#', 4),
      _col('ID', 10),
      _col('TITLE', 30),
      _col('PRIORITY', 10),
      _col('STATUS', 11),
      _col('DUE', 12),
      _col('TAGS', 20),
    ].join(' │ ');

    final divider = '─' * (header.replaceAll(RegExp(r'\x1B\[[0-9;]*m'), '').length);

    print('$_bold$_cyan$header$_reset');
    print('$_dim$divider$_reset');

    for (var i = 0; i < tasks.length; i++) {
      final t = tasks[i];
      final row = [
        _col('${i + 1}', 4),
        _col(t.id, 10),
        _col(Formatter.truncate(t.title, 28), 30),
        _col(Formatter.priority(t.priority), 10 + 15),
        _col(Formatter.status(t.status), 11 + 15),
        _col(Formatter.date(t.dueDate), 12 + 15),
        _col(Formatter.truncate(Formatter.tags(t.tags), 18), 20 + 15),
      ].join(' │ ');
      print(row);
    }

    print('$_dim$divider$_reset');
    print('${_dim}Total: ${tasks.length} task(s)$_reset\n');
  }

  static void renderDetail(Task t) {
    const _reset = '\x1B[0m';
    const _bold = '\x1B[1m';
    const _cyan = '\x1B[36m';

    print('$_bold$_cyan━━━ Task Detail ━━━━━━━━━━━━━━━━━━━━━━━━━━━━$_reset');
    print('  ID          : ${t.id}');
    print('  Title       : ${Formatter.taskTitle(t)}');
    print('  Description : ${t.description.isEmpty ? "—" : t.description}');
    print('  Priority    : ${Formatter.priority(t.priority)}');
    print('  Status      : ${Formatter.status(t.status)}');
    print('  Tags        : ${Formatter.tags(t.tags)}');
    print('  Created     : ${t.createdAt.toIso8601String()}');
    print('  Due Date    : ${Formatter.date(t.dueDate)}');
    if (t.completedAt != null) {
      print('  Completed   : ${t.completedAt!.toIso8601String()}');
    }
    print('$_bold$_cyan━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$_reset\n');
  }

  static String _col(String text, int width) {
    final visible = text.replaceAll(RegExp(r'\x1B\[[0-9;]*m'), '');
    final pad = width - visible.length;
    return text + (' ' * (pad > 0 ? pad : 0));
  }
}
