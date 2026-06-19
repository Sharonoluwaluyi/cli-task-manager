# cli-task-manager

An advanced terminal task manager written in Dart. Features persistent JSON storage, composable filtering, heap-based priority queues, ANSI color output, and a clean command pattern architecture.

## Features

- **Priority Queue** — Generic heap-based `PriorityQueue<T>` with O(log n) insert/extract, used for priority-sorted listing
- **JSON Persistence** — Atomic write via temp-file rename to `~/.task_manager/tasks.json`
- **Composable Filters** — Functional `TaskFilter` with `and()`, `or()`, `not()` combinators
- **Rich Table Output** — ANSI color-coded table; overdue tasks in red, done tasks dimmed, priorities color-coded
- **Command Pattern** — Each operation is a `Command` subclass: `AddCommand`, `ListCommand`, `CompleteCommand`, `EditCommand`, `DeleteCommand`
- **Sorting** — Sort by priority (heap), created date, due date, or status

## Quick Start

```bash
dart pub get
dart run bin/task_manager.dart help
```

### Examples

```bash
dart run bin/task_manager.dart add --title "Fix auth bug" --priority critical --tags backend,auth --due 2025-07-01
dart run bin/task_manager.dart add --title "Update README" --priority low
dart run bin/task_manager.dart list
dart run bin/task_manager.dart list --priority critical
dart run bin/task_manager.dart list --overdue
dart run bin/task_manager.dart list --search "auth" --sort due
dart run bin/task_manager.dart complete 1
dart run bin/task_manager.dart edit 1 --title "Fix auth bug (P0)" --priority critical
dart run bin/task_manager.dart delete 2
```

## Project Structure

```
cli-task-manager/
├── bin/
│   └── task_manager.dart         # Entrypoint, command dispatch
├── lib/
│   ├── cli_task_manager.dart     # Barrel export
│   └── src/
│       ├── models/
│       │   ├── task.dart         # Task model with serialization
│       │   └── priority.dart     # Priority enum with ordering + ANSI colors
│       ├── storage/
│       │   ├── task_repository.dart    # Abstract repository
│       │   └── json_file_storage.dart  # Atomic JSON file backend
│       ├── queue/
│       │   └── priority_queue.dart     # Heap-based generic PriorityQueue<T>
│       ├── filters/
│       │   └── task_filter.dart        # Composable filter predicates
│       ├── commands/
│       │   ├── command.dart
│       │   ├── add_command.dart
│       │   ├── list_command.dart
│       │   ├── complete_command.dart
│       │   ├── edit_command.dart
│       │   └── delete_command.dart
│       └── display/
│           ├── formatter.dart          # ANSI formatters for priority/status/dates
│           └── table_renderer.dart     # Colored table output
└── pubspec.yaml
```
