# Changelog

## 2026-12-29 — v1.0 requirement-change task package

- Task package for ClawHunt problem 18843 (Flutter 移动端 · 需求变更 · 困难).
- Starting workspace: the feature-complete "GymFlow" app — check-in form, undo,
  tag-filtered History list, weekly streak — 33 passing tests,
  `flutter analyze --fatal-infos` clean.
- The change request (three user asks):
  - a third tab `Monthly` that groups records by calendar month (newest month
    first, a header per month with `yyyy-MM` and its record count);
  - one tag filter shared by History and Monthly (`AppState.filterTag`,
    `setFilterTag`, `visibleCheckIns`, `kAllTag`);
  - a `Showing X of Y` line on both tabs;
  - all existing behaviour unchanged.
- Reference: `solution/reference.patch` (11530 B) adds `lib/src/month_group.dart`
  (`MonthGroup.group`: newest month first, newest date first inside a month,
  stable ties, unmodifiable items), `lib/src/tag_catalog.dart` (`kDefaultTags`,
  `kAllTag`), extends `AppState` and rewrites `HomeScreen` into a 3-tab shell
  with a shared `_FilterBar`.
- Verifier: SHA-256 guard over the nine shipped test files,
  `flutter analyze --fatal-infos`, 33 baseline tests, plus 3 case files
  (23 new tests; 56 total on the reference). Reward written once.
- Mutation matrix: 11 mutants, all caught — month order (to be oldest first /
  unsorted), inside-month order, unstable ties, mutable items, filter not
  applied, unknown tag treated as all, redundant notification, missing filter
  bar in Monthly, missing Monthly tab, plus the untouched initial workspace.
- Docs: provenance, licenses, run logs, mutation results, screenshots.
