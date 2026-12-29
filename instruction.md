# GymFlow — change request: monthly view and a shared tag filter

You are the engineer on **GymFlow**, a Flutter gym-class attendance app in
`/app`. The app is feature complete (check-in form, undo, tag-filtered History
list, weekly streak) and its 33 tests pass with a clean
`flutter analyze --fatal-infos`. Real users have asked for a change.

## The change request

> We log a lot of classes. The History list is one long flat list and the tag
> chips only live inside that tab. We want:
>
> 1. **a third tab** called `Monthly` that groups the records by calendar
>    month, newest month first, with a header per month showing `yyyy-MM` and
>    how many records it has;
> 2. **one tag filter shared by both tabs** — pick `strength` in History and the
>    Monthly tab must already be filtered when you open it, and vice versa;
> 3. **a "Showing X of Y" line** on both tabs so it is clear how much of the
>    store the filter is hiding;
> 4. the existing behaviour must not change: the Check in tab, undo, the
>    History rows, the weekly streak and the tag chips keep working exactly as
>    they do today.

Deliver the modified `/app` tree. The nine shipped test files must stay
byte-identical and keep passing.

## Environment

- Flutter 3.27.3 / Dart 3.6.1 in the image, working copy `/app`, dependencies
  cached. Commands:

```
cd /app
flutter pub get --offline
flutter analyze --fatal-infos
flutter test
```

No network, no GPU at test time.

## Required public API (the verifier compiles against these exact names)

### `lib/src/tag_catalog.dart` (new)

```dart
const List<String> kDefaultTags = ['cardio', 'strength', 'mobility'];
const String kAllTag = 'all';
```

The check-in form and both tag chip rows use these instead of a hard-coded list.

### `lib/src/month_group.dart` (new)

```dart
class MonthGroup {
  const MonthGroup({required this.year, required this.month, required this.items});

  final int year;
  final int month;
  final List<CheckIn> items;

  String get label;   // 'yyyy-MM', e.g. '2026-12'
  int get count;      // items.length

  /// Groups [items] by calendar month.
  static List<MonthGroup> group(Iterable<CheckIn> items);
}
```

`group` rules — they are graded exactly:

- months come **newest first** (a record in January 2027 comes before December
  2026); months without records are omitted;
- inside a month the records are ordered **newest date first**;
- records that share the same date keep the order in which they were given
  (a stable sort — the input order decides the tie);
- a record's calendar day decides its month and its position; the time of day
  is ignored;
- `items` is unmodifiable (the verifier asserts `add` throws).

### `AppState` (`lib/src/state/app_state.dart`)

```dart
String get filterTag;              // starts at kAllTag
void setFilterTag(String tag);      // notifies listeners only when it changes
List<CheckIn> get visibleCheckIns;  // records matching filterTag, stored order
```

- `filterTag` starts as `kAllTag` and `visibleCheckIns` then returns every
  record in stored order.
- `setFilterTag` is exact and case-sensitive: an unknown tag shows **nothing**,
  not everything. `'Cardio'` and `'card'` are unknown.
- `visibleCheckIns` reflects records logged or undone afterwards without
  needing another `setFilterTag` call.

## UI requirements (graded through the widget tree)

- `HomeScreen` has three destinations: `Check in`, `History`, `Monthly`, in
  that order. Tapping `Monthly` opens the month view.
- Both tabs render the same tag chips — `all`, `cardio`, `strength`,
  `mobility` — and a `Text` reading exactly `Showing X of Y` where X is the
  number of visible records and Y is the store size.
- The Monthly tab renders, for each month, a header containing the `label`
  text and a `Text` reading `N check-in` for a single record or
  `N check-ins` otherwise, then one `ListTile` per record of that month in the
  order given by `MonthGroup.group`.
- An empty result (or an empty store) shows `No check-ins yet` in both tabs.
- Switching tabs must not lose the filter; the chip selection in one tab is the
  chip selection in the other.

## Constraints

- Do not change the `CheckIn` model, `CheckInRepository` public surface, the
  `AttendanceStats` API, or the seed data.
- Keep every baseline test passing; they are checked byte-for-byte before the
  suite runs.
- `flutter analyze --fatal-infos` must stay clean; `prefer_const_constructors`,
  `prefer_final_locals` and `avoid_print` are enforced.

## Graded tests

The verifier runs a SHA-256 guard over the nine shipped test files, then
`flutter analyze --fatal-infos`, then the 33 baseline tests plus its own cases:

- `MonthGroup.group` ordering — cross-year, gaps, newest-first inside a month,
  stable ties, time-of-day, empty input, unmodifiable items, every record
  exactly once;
- the shared filter — default `all`, narrowing, stored order preserved,
  one notification per real change, unknown tags, logging and undo while
  filtered;
- the widget level — third tab, headers and counts, newest month on top
  (checked by vertical position), the filter shared across tabs, the empty
  state on both tabs.
