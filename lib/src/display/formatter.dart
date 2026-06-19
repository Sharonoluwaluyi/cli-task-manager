import '../models/priority.dart';
import '../models/task.dart';

const _reset = '\x1B[0m';
const _bold = '\x1B[1m';
const _dim = '\x1B[2m';
const _red = '\x1B[31m';
const _green = '\x1B[32m';
const _yellow = '\x1B[33m';
const _cyan = '\x1B[36m';
const _white = '\x1B[37m';
const _bgRed = '\x1B[41m';
const _strikethrough = '\x1B[9m';

class Formatter {
  static String priority(Priority p) {
    return '${p.ansiColor}$_bold${p.label}$_reset';
  }

  static String status(TaskStatus s) {
    switch (s) {
      case TaskStatus.pending:
        return '${_yellow}pending   $_reset';
      case TaskStatus.inProgress:
        return '${_cyan}in_prog   $_reset';
      case TaskStatus.done:
        return '${_green}done      $_reset';
      case TaskStatus.cancelled:
        return '${_dim}cancelled $_reset';
    }
  }

  static String date(DateTime? d) {
    if (d == null) return '${_dim}—         $_reset';
    final now = DateTime.now();
    final diff = d.difference(now);
    final str = '${d.year}-${_pad(d.month)}-${_pad(d.day)}';
    if (diff.isNegative) {
      return '$_bgRed$_bold$str$_reset';
    }
    if (diff.inDays <= 1) {
      return '$_red$str$_reset';
    }
    if (diff.inDays <= 7) {
      return '$_yellow$str$_reset';
    }
    return '$_white$str$_reset';
  }

  static String taskTitle(Task t) {
    if (t.status == TaskStatus.done) {
      return '$_dim$_strikethrough${t.title}$_reset';
    }
    if (t.isOverdue) {
      return '$_red${t.title}$_reset';
    }
    return '$_bold${t.title}$_reset';
  }

  static String tags(List<String> tags) {
    if (tags.isEmpty) return '${_dim}none$_reset';
    return tags.map((t) => '$_cyan#$t$_reset').join(' ');
  }

  static String _pad(int v) => v.toString().padLeft(2, '0');

  static String truncate(String s, int maxLen) {
    if (s.length <= maxLen) return s;
    return '${s.substring(0, maxLen - 1)}…';
  }
}
