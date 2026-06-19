import 'dart:convert';
import 'dart:io';
import '../models/task.dart';
import 'task_repository.dart';

class JsonFileStorage implements TaskRepository {
  final String filePath;

  JsonFileStorage({String? path})
      : filePath = path ?? _defaultPath();

  static String _defaultPath() {
    final home = Platform.environment['HOME'] ?? Directory.current.path;
    return '$home/.task_manager/tasks.json';
  }

  Future<void> _ensureDir() async {
    final dir = Directory(File(filePath).parent.path);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  @override
  Future<List<Task>> getAll() async {
    await _ensureDir();
    final file = File(filePath);
    if (!await file.exists()) return [];
    try {
      final content = await file.readAsString();
      final list = jsonDecode(content) as List;
      return list
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<Task?> getById(String id) async {
    final all = await getAll();
    try {
      return all.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Task task) async {
    final all = await getAll();
    final idx = all.indexWhere((t) => t.id == task.id);
    if (idx >= 0) {
      all[idx] = task;
    } else {
      all.add(task);
    }
    await saveAll(all);
  }

  @override
  Future<void> delete(String id) async {
    final all = await getAll();
    all.removeWhere((t) => t.id == id);
    await saveAll(all);
  }

  @override
  Future<void> saveAll(List<Task> tasks) async {
    await _ensureDir();
    final tmp = File('$filePath.tmp');
    final encoded = const JsonEncoder.withIndent('  ')
        .convert(tasks.map((t) => t.toJson()).toList());
    await tmp.writeAsString(encoded);
    await tmp.rename(filePath);
  }
}
