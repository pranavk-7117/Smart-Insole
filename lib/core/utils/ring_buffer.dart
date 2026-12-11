/// Fixed-capacity circular buffer for in-memory time-series windows
/// (e.g., 10 Hz raw readings for 10 min, or 1 Hz exposure bins for 60 min).
class RingBuffer<T> {
  RingBuffer(this.capacity)
    : assert(capacity > 0, 'RingBuffer capacity must be positive'),
      _buffer = List<T?>.filled(capacity, null);

  final int capacity;
  final List<T?> _buffer;
  int _head = 0;
  int _count = 0;

  int get length => _count;
  bool get isEmpty => _count == 0;
  bool get isFull => _count == capacity;

  void add(T value) {
    _buffer[_head] = value;
    _head = (_head + 1) % capacity;
    if (_count < capacity) {
      _count++;
    }
  }

  void clear() {
    for (int i = 0; i < capacity; i++) {
      _buffer[i] = null;
    }
    _head = 0;
    _count = 0;
  }

  /// Returns elements from oldest to newest.
  List<T> toList() {
    if (_count == 0) return <T>[];
    final List<T> result = <T>[];
    final int start = (_head - _count + capacity) % capacity;
    for (int i = 0; i < _count; i++) {
      final T? item = _buffer[(start + i) % capacity];
      if (item != null) {
        result.add(item);
      }
    }
    return result;
  }

  /// Returns the newest element or null if empty.
  T? get latest {
    if (_count == 0) return null;
    return _buffer[(_head - 1 + capacity) % capacity];
  }

  /// Returns the oldest element or null if empty.
  T? get oldest {
    if (_count == 0) return null;
    final int start = (_head - _count + capacity) % capacity;
    return _buffer[start];
  }
}
