import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/month_group.dart';
import 'package:gymflow/src/tag_catalog.dart';

CheckIn _c(String id, int y, int m, int d, {String tag = 'cardio', String name = 'Class'}) =>
    CheckIn(id: id, className: name, date: DateTime(y, m, d), tag: tag);

void main() {
  group('MonthGroup.group', () {
    test('puts the newest month first and labels it yyyy-MM', () {
      final groups = MonthGroup.group([
        _c('a', 2026, 11, 25),
        _c('b', 2026, 12, 1),
        _c('c', 2026, 12, 9),
      ]);
      expect(groups.map((g) => g.label), ['2026-12', '2026-11']);
      expect(groups.first.year, 2026);
      expect(groups.first.month, 12);
      expect(groups.first.count, 2);
      expect(groups.last.count, 1);
    });

    test('orders across a year boundary', () {
      final groups = MonthGroup.group([
        _c('a', 2026, 12, 28),
        _c('b', 2027, 1, 4),
        _c('c', 2027, 1, 11),
      ]);
      expect(groups.map((g) => g.label), ['2027-01', '2026-12']);
    });

    test('omits months without records', () {
      final groups = MonthGroup.group([
        _c('a', 2026, 12, 1),
        _c('b', 2026, 10, 5),
      ]);
      expect(groups.map((g) => g.label), ['2026-12', '2026-10']);
    });

    test('sorts inside a month newest date first', () {
      final groups = MonthGroup.group([
        _c('a', 2026, 12, 1),
        _c('c', 2026, 12, 20),
        _c('b', 2026, 12, 9),
      ]);
      expect(groups.single.items.map((e) => e.id), ['c', 'b', 'a']);
    });

    test('records that share a date keep the order they were given', () {
      final groups = MonthGroup.group([
        _c('first', 2026, 12, 9),
        _c('second', 2026, 12, 9),
        _c('third', 2026, 12, 9),
        _c('later', 2026, 12, 20),
      ]);
      expect(groups.single.items.map((e) => e.id), ['later', 'first', 'second', 'third']);
    });

    test('a large group of records on one date still keeps the input order', () {
      // A sort that is not stable scrambles ties once the group is big enough
      // for the library sort to stop using insertion sort.
      final sameDay = [
        for (var i = 0; i < 60; i++) _c('t$i', 2026, 12, 9, name: 'Class$i'),
      ];
      final groups = MonthGroup.group(sameDay);
      expect(groups.single.items.map((e) => e.id), [for (var i = 0; i < 60; i++) 't$i']);
    });

    test('time of day does not move a record into another day', () {
      final groups = MonthGroup.group([
        CheckIn(id: 'late', className: 'Yoga', date: DateTime(2026, 12, 9, 23, 59), tag: 'mobility'),
        CheckIn(id: 'early', className: 'Spin', date: DateTime(2026, 12, 9, 0, 1), tag: 'cardio'),
      ]);
      expect(groups.single.items.map((e) => e.id), ['late', 'early']);
    });

    test('an empty input gives no groups', () {
      expect(MonthGroup.group(const []), isEmpty);
    });

    test('the items of a group cannot be mutated by the caller', () {
      final groups = MonthGroup.group([_c('a', 2026, 12, 1)]);
      expect(() => groups.single.items.add(_c('x', 2026, 12, 2)), throwsUnsupportedError);
    });

    test('groups keep every record exactly once', () {
      final items = [
        for (var i = 0; i < 40; i++) _c('r$i', 2025 + i % 3, 1 + i % 12, 1 + i % 27),
      ];
      final groups = MonthGroup.group(items);
      final ids = [for (final g in groups) ...g.items.map((e) => e.id)]..sort();
      expect(ids.length, items.length);
      expect(ids.toSet().length, items.length);
    });
  });

  group('tag catalog', () {
    test('exposes the default tags and the all tag', () {
      expect(kDefaultTags, ['cardio', 'strength', 'mobility']);
      expect(kAllTag, 'all');
    });
  });
}
