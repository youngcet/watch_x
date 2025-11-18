import 'package:flutter/foundation.dart';

/// A lightweight reactive state container that maps keys in a `Map`
/// to individual [ValueNotifier] instances.
///
/// `WatchX` allows you to:
/// - Store a map of values of type `T` (which must extend [Map])
/// - Automatically create and manage [ValueNotifier]s for each key
/// - Listen to individual fields without rebuilding the entire object
///
/// This is useful for simple reactive state needs where you want to
/// observe changes to specific keys independently.
///
/// Example:
/// ```dart
/// final watch = WatchX({
///   "counter": 0,
///   "user": "John",
/// });
///
/// watch.watch("counter")?.addListener(() {
///   print("Counter changed: ${watch.watch("counter")?.value}");
/// });
///
/// watch.watchers["counter"]?.value = 5; // Triggers listener
/// ```
class WatchX<T extends Map> {
  /// Internal storage of the source map.
  ///
  /// This is the initial data used to create [ValueNotifier]s.
  final T _value;

  /// Holds a [ValueNotifier] for each key in the provided map.
  ///
  /// Each notifier allows fine-grained reactivity by listening to
  /// changes on individual fields.
  final Map<String, ValueNotifier<dynamic>> _watchers = {};

  /// Creates a new instance of [WatchX] and initializes watchers
  /// for every field in the map.
  ///
  /// The constructor immediately calls [_init] to populate the
  /// [_watchers] map with [ValueNotifier]s.
  WatchX(this._value) {
    _init();
  }

  /// Returns the internal collection of watchers.
  ///
  /// This allows external access to all [ValueNotifier] instances,
  /// should you need to iterate over or update them manually.
  Map<String, ValueNotifier<dynamic>> get watchers => _watchers;

  /// Initializes or updates the [ValueNotifier]s based on the
  /// values in the original map.
  ///
  /// For each key/value pair:
  /// - If a watcher already exists, its value is updated
  /// - Otherwise, a new [ValueNotifier] is created
  ///
  /// This method ensures the watchers always stay in sync with
  /// the source map.
  void _init() {
    _value.forEach((key, val) {
      if (_watchers.containsKey(key)) {
        _watchers[key]!.value = val;
      } else {
        _watchers[key] = ValueNotifier(val);
      }
    });
  }

  /// Retrieves the [ValueNotifier] associated with the given [key].
  ///
  /// Returns `null` if the key does not exist or was not initialized.
  ///
  /// Example:
  /// ```dart
  /// final countNotifier = watchX.watch("counter");
  /// countNotifier?.value++; // Update the value reactively
  /// ```
  ValueNotifier<dynamic>? watch(String key) => _watchers[key];
}
