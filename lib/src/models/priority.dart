enum Priority implements Comparable<Priority> {
  critical,
  high,
  normal,
  low;

  static Priority fromString(String value) {
    return Priority.values.firstWhere(
      (p) => p.name.toLowerCase() == value.toLowerCase(),
      orElse: () => Priority.normal,
    );
  }

  @override
  int compareTo(Priority other) {
    return index.compareTo(other.index);
  }

  int get weight {
    switch (this) {
      case Priority.critical:
        return 0;
      case Priority.high:
        return 1;
      case Priority.normal:
        return 2;
      case Priority.low:
        return 3;
    }
  }

  String get ansiColor {
    switch (this) {
      case Priority.critical:
        return '\x1B[31m';
      case Priority.high:
        return '\x1B[33m';
      case Priority.normal:
        return '\x1B[36m';
      case Priority.low:
        return '\x1B[37m';
    }
  }

  String get label {
    switch (this) {
      case Priority.critical:
        return 'CRITICAL';
      case Priority.high:
        return 'HIGH    ';
      case Priority.normal:
        return 'NORMAL  ';
      case Priority.low:
        return 'LOW     ';
    }
  }
}
