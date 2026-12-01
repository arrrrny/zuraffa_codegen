/// Request-scoped key/value state carried through one generation session.
///
/// A plugin gets the store instead of global state, so two sessions (or two
/// tests) never see each other's values, and a listener can react when a
/// later plugin updates a key.
library;

/// A listener invoked when a stored value changes.
typedef VoidCallback = void Function();

/// A typed key/value store with per-key change listeners.
class ContextStore {
  final Map<String, dynamic> _data = {};
  final Map<String, Set<VoidCallback>> _listeners = {};

  /// The value under [key], or [defaultValue] when absent.
  ///
  /// Throws when the key holds a different type — a silent cast would push
  /// the failure into the consumer.
  T get<T>(String key, {T Function()? defaultValue}) {
    if (_data.containsKey(key)) {
      final value = _data[key];
      if (value is T) return value;
      throw StateError('Key has different type: $key');
    }
    if (defaultValue != null) return defaultValue();
    throw StateError('Key not found: $key');
  }

  /// The value under [key], or null when absent or of another type.
  T? getOrNull<T>(String key) {
    final value = _data[key];
    return value is T ? value : null;
  }

  /// Stores [value] under [key] and notifies that key's listeners.
  void set<T>(String key, T value) {
    _data[key] = value;
    _notifyListeners(key);
  }

  /// Removes [key] and notifies its listeners.
  void remove(String key) {
    _data.remove(key);
    _notifyListeners(key);
  }

  /// Whether [key] is present.
  bool has(String key) => _data.containsKey(key);

  /// Drops every value and listener.
  void clear() {
    _data.clear();
    _listeners.clear();
  }

  /// Registers [callback] for changes to [key].
  void addListener(String key, VoidCallback callback) {
    _listeners.putIfAbsent(key, () => <VoidCallback>{}).add(callback);
  }

  /// Removes a previously added [callback].
  void removeListener(String key, VoidCallback callback) {
    _listeners[key]?.remove(callback);
  }

  void _notifyListeners(String key) {
    for (final callback in _listeners[key] ?? const <VoidCallback>{}) {
      callback();
    }
  }

  /// A read-only snapshot, for reports and receipts.
  Map<String, dynamic> toJson() => Map.unmodifiable(_data);
}
