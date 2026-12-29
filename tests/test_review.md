# Test review (independent engineer checklist) — requirement-change task

Reviewer: WorkBuddy Agent (task author), checked against the customer brief's
acceptance criteria. Date: 2026-12-29.

| # | Question | Verdict | Evidence / fix |
| --- | --- | --- | --- |
| 1 | Do the cases test only the requested change and the preserved behaviour? | PASS | Three case files: `MonthGroup.group` ordering (8 cases), the shared filter on `AppState` (7), the 3-tab UI (5). They import `month_group.dart` and `tag_catalog.dart` only, plus the existing `AppState`/`HomeScreen`. |
| 2 | Is the required API named in the instruction so the cases compile? | PASS | `instruction.md` lists the exact class, constructors, fields, getters and static `MonthGroup.group` signature, plus the `AppState` members. |
| 3 | Are ordering rules unambiguous and graded? | PASS | Newest month first; newest date first inside a month; equal dates keep input order; time of day ignored; empty months omitted; `items` unmodifiable. Every rule has a case. |
| 4 | Does the baseline fail until the change is done? | PASS | Untouched workspace: `analyze_rc=1`, 7 failing tests, `reward=0.0` (`docs/run_logs/baseline_detail.log`: `uri_does_not_exist`, `undefined_getter`). |
| 5 | Does the reference pass everything? | PASS | `reward=1.0`, `analyze_rc=0`, `test_rc=0`, `+56: All tests passed!`. |
| 6 | Do incomplete or gaming changes fail? | PASS | 11 mutants, all caught (`docs/run_logs/mutation_results.json`). |
| 7 | Is a stable tie-break actually detectable? | PASS | Dart's `List.sort` is not stable; with 60 same-date records a plain `sort` scrambles the order (`n=40` already: element 0 becomes i13). The case uses 60 same-day records so an unstable sort fails; found and fixed during review (the 4-record tie case alone passed a plain sort). |
| 8 | Is the shared filter verified across the two tabs, not just in AppState? | PASS | The widget case taps `cardio` in History, switches to Monthly, asserts `Showing 1 of 3`, only that record, the month count, then switches the chip back to `all`. |
| 9 | Is the newest-first month order checked by position, not by list order? | PASS | `change_widget_test` reads `tester.getTopLeft(find.text(label)).dy` for three months and asserts the vertical order. |
| 10 | Any hidden dependency, network call or GPU need at test time? | PASS | Flutter SDK only; flutter_tester; no sockets. |
| 11 | Is `reward.txt` / `reward.json` written exactly once? | PASS | `tests/test.sh` writes both once at the end; missing workspace prints `ENV_ERROR` and exits before writing. |
| 12 | Is the reference solution itself clean under the repo lints? | PASS | `prefer_const_constructors`, `prefer_final_locals`, `avoid_print` all satisfied; new files use relative imports. |

## Notes

- The instruction fixes one internal file layout (`month_group.dart` and
  `tag_catalog.dart`) because the verifier imports `MonthGroup` directly. That
  is declared in the instruction as required public API, so the "any correct
  implementation passes" property holds for the behaviour and for the UI tree
  (any grouping, any widget layout with the required text and order).
- The baseline test `home_screen_test` asserts two `Yoga` and two `Spin` rows
  are on screen at once; the Monthly headers therefore must stay compact (the
  reference uses a short `Padding` + `Row` header, not a `ListTile`), which is
  the intended layout constraint carried over from the feature baseline.

## Fixes made during review

- First reference draft failed `home_screen_test` (only one `Yoga` visible)
  because each `ListTile` was taller; switched to a compact header and denser
  rows so all 7 seed rows still fit in the 800×600 test surface.
- The tie-stability case with 4 records passed a plain `sort`; added the
  60-same-day case after measuring Dart's sort behaviour.
- Regenerated `reference.patch` with `git diff --cached --output=...` to keep
  it UTF-8/LF.
