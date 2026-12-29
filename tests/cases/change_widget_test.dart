import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymflow/src/data/check_in_repository.dart';
import 'package:gymflow/src/models/check_in.dart';
import 'package:gymflow/src/state/app_state.dart';
import 'package:gymflow/src/ui/home_screen.dart';

CheckIn _c(String id, String name, String tag, int y, int m, int d) =>
    CheckIn(id: id, className: name, date: DateTime(y, m, d), tag: tag);

void main() {
  group('Monthly tab', () {
    testWidgets('adds a third tab labelled Monthly', (tester) async {
      final state = AppState(repository: CheckInRepository());
      await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));

      expect(find.text('Monthly'), findsOneWidget);
      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 7 of 7'), findsOneWidget);
    });

    testWidgets('shows a header per month with its count and the month records', (tester) async {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('a', 'Yoga', 'mobility', 2026, 11, 25),
        _c('b', 'Spin', 'cardio', 2026, 12, 1),
        _c('c', 'HIIT', 'strength', 2026, 12, 16),
      ]));
      await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));
      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();

      expect(find.text('2026-12'), findsOneWidget);
      expect(find.text('2 check-ins'), findsOneWidget);
      expect(find.text('2026-11'), findsOneWidget);
      expect(find.text('1 check-in'), findsOneWidget);
      expect(find.text('Spin'), findsOneWidget);
      expect(find.text('HIIT'), findsOneWidget);
    });

    testWidgets('months are listed newest first', (tester) async {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('old', 'Yoga', 'mobility', 2026, 10, 5),
        _c('new', 'Spin', 'cardio', 2027, 1, 4),
        _c('mid', 'HIIT', 'strength', 2026, 12, 16),
      ]));
      await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));
      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();

      final labels = ['2027-01', '2026-12', '2026-10'];
      final ys = [for (final l in labels) tester.getTopLeft(find.text(l)).dy];
      expect(ys[0] < ys[1] && ys[1] < ys[2], isTrue);
    });

    testWidgets('the filter chips are shared with the flat History tab', (tester) async {
      final state = AppState(repository: CheckInRepository(initial: [
        _c('a', 'Yoga', 'mobility', 2026, 12, 1),
        _c('b', 'Spin', 'cardio', 2026, 12, 2),
        _c('c', 'HIIT', 'strength', 2026, 12, 3),
      ]));
      await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'cardio'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 1 of 3'), findsOneWidget);

      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 1 of 3'), findsOneWidget);
      expect(find.text('Spin'), findsOneWidget);
      expect(find.text('Yoga'), findsNothing);
      expect(find.text('HIIT'), findsNothing);
      expect(find.text('1 check-in'), findsOneWidget);
      expect(find.text('2026-12'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'all'));
      await tester.pumpAndSettle();
      expect(find.text('Showing 3 of 3'), findsOneWidget);
      expect(find.text('3 check-ins'), findsOneWidget);
    });

    testWidgets('an empty store shows the empty message on both tabs', (tester) async {
      final state = AppState(repository: CheckInRepository(initial: const []));
      await tester.pumpWidget(MaterialApp(home: HomeScreen(state: state)));

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('No check-ins yet'), findsOneWidget);

      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      expect(find.text('No check-ins yet'), findsOneWidget);
      expect(find.text('Showing 0 of 0'), findsOneWidget);
    });
  });
}
