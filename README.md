# GymFlow — Harbor task package (Flutter requirement change)

A complete, offline, deterministically verifiable benchmark task for the
ClawHunt brief **"B5 需求变更·Flutter 移动端·困难·#09830"** (problem 18843).

## What is in the box

| Customer requirement | Where it lives |
| --- | --- |
| 一道完整的「Flutter 移动端·需求变更」题 | `instruction.md`, `task.toml` |
| 任务说明 | `instruction.md` (change request + exact required public API) |
| 初始 workspace | `environment/app/` — feature-complete GymFlow, 33 passing tests, `flutter analyze --fatal-infos` clean |
| 参考解 | `solution/reference.patch` + `solution/solve.sh` |
| verifier | `tests/test.sh` + `tests/cases/*.dart` (23 new tests; 56 total with the 33 baseline) |
| 独立复核 | `tests/test_review.md` |
| 来源与授权 | `docs/provenance.md`, `docs/licenses.md` |
| 实跑日志 / 变异 / 截图 | `docs/run_logs/`, `tests/run_mutations.py`, `docs/screenshots/` |

## The change request

Start from the **feature-complete** app and deliver three user asks without
breaking anything:

1. **third tab `Monthly`** — records grouped by calendar month, newest month
   first, a header per month showing `yyyy-MM` and its count (`N check-in` /
   `N check-ins`), records of a month newest date first, stable on equal dates;
2. **one tag filter shared by History and Monthly** — `AppState.filterTag`,
   `setFilterTag`, `visibleCheckIns`, `kAllTag`; an unknown tag shows nothing
   (exact, case-sensitive); one notification per real change;
3. **`Showing X of Y`** on both tabs, and `No check-ins yet` for an empty
   result.

New public API required by the verifier: `lib/src/month_group.dart`
(`MonthGroup`, `MonthGroup.group`, `label`, `count`, unmodifiable `items`) and
`lib/src/tag_catalog.dart` (`kDefaultTags`, `kAllTag`). The 9 shipped test
files must stay byte-identical; `CheckIn`, `CheckInRepository`,
`AttendanceStats` and the seed data must not change.

## Verified locally (Windows, Flutter 3.27.3, Dart 3.6.1)

- Baseline: `analyze_rc=1` (`uri_does_not_exist`, `undefined_getter`), 7
  failing tests, `reward=0.0`.
- Reference: `analyze_rc=0`, `test_rc=0`, `+56: All tests passed!`, `reward=1.0`.
- Mutation matrix (11 mutants, `docs/run_logs/mutation_results.json`): oldest-first
  months, unsorted months, stored order inside a month, unstable tie sort,
  mutable `items`, filter not applied, unknown tag → all, redundant
  notification, missing filter bar in Monthly, missing Monthly tab, untouched
  baseline — all fail.
- Note found during review: Dart's `List.sort` is not stable; a 60-same-date
  case is what catches a plain `sort`.

## Verifier

```
bash tests/test.sh    # GYMFLOW_ROOT=/app GYMFLOW_CASES_DIR=/tests/cases GYMFLOW_OUT_DIR=/logs/verifier
```

1. SHA-256 of the nine shipped test files (any change → `baseline_ok=0`).
2. `flutter analyze --fatal-infos`.
3. `flutter test --reporter expanded` over the 33 baseline + 23 new cases.
4. One `reward.txt` / `reward.json` write; `ENV_ERROR` and no score if the
   workspace is missing.

## Applying the reference solution

```
bash solution/solve.sh
# or, from a clone of this repository (run from the repository root):
git apply --directory=environment/app solution/reference.patch
cp tests/cases/*.dart environment/app/test/_verify/
cd environment/app && flutter test
```

## Environment

`environment/Dockerfile` uses `ghcr.io/cirruslabs/flutter:3.27.3` (pinned),
git + python3, `COPY app/ /app`, `flutter pub get` + warm-up at build time; no
network, no GPU at test time; Flutter SDK dependencies only.

## Provenance

All code, fixtures and tests written for this task (WorkBuddy Agent), MIT;
`instruction.md`/`docs` CC BY 4.0. Seed data is synthetic. No customer data,
credentials, PII or paid third-party media. See `docs/provenance.md`.
