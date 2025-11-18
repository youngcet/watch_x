import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watch_x/watch_x.dart';

void main() {
  group('WatchX', () {
    test('initializes watchers from map', () {
      final watchx = WatchX({
        "counter": 10,
        "name": "Yung",
      });

      expect(watchx.watch("counter")!.value, 10);
      expect(watchx.watch("name")!.value, "Yung");
    });

    test('updates notifier value', () {
      final watchx = WatchX({"counter": 0});
      final notifier = watchx.watch("counter")!;

      notifier.value++;
      expect(notifier.value, 1);
    });

    test('changes propagate to listeners', () {
      final watchx = WatchX({"counter": 0});
      final notifier = watchx.watch("counter")!;

      int? observed;
      notifier.addListener(() {
        observed = notifier.value;
      });

      notifier.value = 5;

      expect(observed, 5);
    });

    test('returns null for missing key', () {
      final watchx = WatchX({"counter": 0});
      expect(watchx.watch("missing"), isNull);
    });
  });
}
