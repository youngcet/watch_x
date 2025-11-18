import 'package:flutter/material.dart';

/// A widget that builds itself based on multiple [ValueNotifier]s.
///
/// `XListenableBuilder` allows you to listen to a map of
/// `ValueNotifier`s and rebuild only when any of the observed
/// values change. It supports multiple notifiers without nesting
/// multiple `ValueListenableBuilder`s manually.
///
/// Example usage:
/// ```dart
/// XListenableBuilder(
///   watchers: watchX.watchers,
///   builder: (context, values) {
///     return Column(
///       children: [
///         Text('Counter: ${values["counter"]}'),
///         Text('Name: ${values["name"]}'),
///       ],
///     );
///   },
/// );
/// ```
class XListenableBuilder extends StatelessWidget {
  /// Map of `ValueNotifier`s to observe.
  ///
  /// The keys are used to identify each notifier, and the values
  /// are the actual `ValueNotifier` instances.
  final Map<String, ValueNotifier<dynamic>> watchers;

  /// Builder function called whenever any of the observed `ValueNotifier`s change.
  ///
  /// Provides the `BuildContext` and a map of the current values
  /// for each key in [watchers].
  final Widget Function(BuildContext context, Map<String, dynamic> values)
      builder;

  /// Creates an [XListenableBuilder].
  ///
  /// Requires a [watchers] map and a [builder] function.
  const XListenableBuilder({
    super.key,
    required this.watchers,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    /// Recursively builds nested [ValueListenableBuilder]s for each key.
    ///
    /// [keys] – the list of keys to observe,
    /// [index] – current key index in the recursion,
    /// [currentValues] – map accumulating the current values of all keys.
    Widget buildNested(
        List<String> keys, int index, Map<String, dynamic> currentValues) {
      if (index >= keys.length) return builder(context, currentValues);

      final key = keys[index];
      final notifier = watchers[key]!;

      return ValueListenableBuilder<dynamic>(
        valueListenable: notifier,
        builder: (context, value, _) {
          currentValues[key] = value;
          return buildNested(keys, index + 1, currentValues);
        },
      );
    }

    return buildNested(watchers.keys.toList(), 0, {});
  }
}
