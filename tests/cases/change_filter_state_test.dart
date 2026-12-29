import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/data/check_in_repository.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/state/app_state.dart';
import 'package:gymflow/src/tag_catalog.dart';

CheckIn _c(String id, String tag, int d) =>
    CheckIn(id: id, className: 'Class$id', date: DateTime(2026, 12, d), tag: tag);

void main() {
  group('shared tag filter', () {
    test('starts on the all tag and shows every record', () {
      final state = AppState(repository: CheckInRepository());
      expect(state.filterTag, kAllTag);
      expect(state.visibleCheckIns.length, state.checkIns.length);
    });

    test('setFilterTag narrows visibleCheckIns and keeps stored order', () {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('a', 'cardio', 1),
        _c('b', 'strength', 2),
        _c('c', 'cardio', 3),
      ]));
      state.setFilterTag('cardio');
      expect(state.filterTag, 'cardio');
      expect(state.visibleCheckIns.map((e) => e.id), ['a', 'c']);
      expect(state.checkIns.map((e) => e.id), ['a', 'b', 'c']);
    });

    test('setFilterTag notifies once only when the tag changes', () {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('a', 'cardio', 1),
      ]));
      var notified = 0;
      state.addListener(() => notified += 1);
      state.setFilterTag('cardio');
      expect(notified, 1);
      state.setFilterTag('cardio');
      expect(notified, 1);
      state.setFilterTag(kAllTag);
      expect(notified, 2);
      expect(state.visibleCheckIns.length, 1);
    });

    test('an unknown tag shows nothing, not everything', () {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('a', 'cardio', 1),
      ]));
      state.setFilterTag('Cardio');
      expect(state.visibleCheckIns, isEmpty);
      state.setFilterTag('card');
      expect(state.visibleCheckIns, isEmpty);
    });

    test('logging a record updates the filtered view and the count', () {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('a', 'cardio', 1),
      ]));
      state.setFilterTag('strength');
      expect(state.visibleCheckIns, isEmpty);
      state.logCheckIn(className: 'HIIT', tag: 'strength');
      expect(state.visibleCheckIns.length, 1);
      expect(state.count, 2);
      expect(state.checkIns.last.className, 'HIIT');
    });

    test('undo removes from the filtered view too', () {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('a', 'cardio', 1),
        _c('b', 'cardio', 2),
      ]));
      state.setFilterTag('cardio');
      expect(state.visibleCheckIns.length, 2);
      expect(state.undoLastCheckIn(), isTrue);
      expect(state.visibleCheckIns.length, 1);
      expect(state.visibleCheckIns.single.id, 'a');
    });

    test('the filter survives records being appended', () {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('a', 'mobility', 1),
      ]));
      state.setFilterTag('mobility');
      state.logCheckIn(className: 'Yoga', tag: 'mobility');
      expect(state.visibleCheckIns.map((e) => e.tag).toSet(), {'mobility'});
      expect(state.visibleCheckIns.length, 2);
      expect(state.count, 2);
    });
  });
}
