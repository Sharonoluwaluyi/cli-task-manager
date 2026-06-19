import '../storage/task_repository.dart';

abstract class Command {
  final String name;
  final String description;
  final TaskRepository repository;

  const Command({
    required this.name,
    required this.description,
    required this.repository,
  });

  Future<void> run(List<String> args);

  void printUsage();
}
