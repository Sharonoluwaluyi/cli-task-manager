class PriorityQueue<T> {
  final List<T> _heap = [];
  final int Function(T a, T b) _comparator;

  PriorityQueue(this._comparator);

  void push(T item) {
    _heap.add(item);
    _siftUp(_heap.length - 1);
  }

  T pop() {
    if (_heap.isEmpty) throw StateError('PriorityQueue is empty');
    final top = _heap.first;
    final last = _heap.removeLast();
    if (_heap.isNotEmpty) {
      _heap[0] = last;
      _siftDown(0);
    }
    return top;
  }

  T get peek {
    if (_heap.isEmpty) throw StateError('PriorityQueue is empty');
    return _heap.first;
  }

  bool get isEmpty => _heap.isEmpty;
  bool get isNotEmpty => _heap.isNotEmpty;
  int get length => _heap.length;

  List<T> drainSorted() {
    final result = <T>[];
    while (isNotEmpty) {
      result.add(pop());
    }
    return result;
  }

  void pushAll(Iterable<T> items) {
    for (final item in items) {
      push(item);
    }
  }

  void _siftUp(int i) {
    while (i > 0) {
      final parent = (i - 1) ~/ 2;
      if (_comparator(_heap[i], _heap[parent]) < 0) {
        _swap(i, parent);
        i = parent;
      } else {
        break;
      }
    }
  }

  void _siftDown(int i) {
    final n = _heap.length;
    while (true) {
      int smallest = i;
      final left = 2 * i + 1;
      final right = 2 * i + 2;
      if (left < n && _comparator(_heap[left], _heap[smallest]) < 0) {
        smallest = left;
      }
      if (right < n && _comparator(_heap[right], _heap[smallest]) < 0) {
        smallest = right;
      }
      if (smallest == i) break;
      _swap(i, smallest);
      i = smallest;
    }
  }

  void _swap(int a, int b) {
    final tmp = _heap[a];
    _heap[a] = _heap[b];
    _heap[b] = tmp;
  }
}
