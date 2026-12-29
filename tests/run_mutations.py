"""Mutation matrix for the GymFlow requirement-change task.

Each mutant starts from the pristine initial workspace plus solution/reference.patch,
then breaks one part of the change; the verifier cases must catch it.
"""
import json
import os
import shutil
import subprocess

PKG = r'C:\Users\w\clawhunt\products\flutter_change'
BASE = os.path.join(PKG, 'environment', 'app')
CASES = os.path.join(PKG, 'tests', 'cases')
PATCH = os.path.join(PKG, 'solution', 'reference.patch')
WORK = os.path.join(PKG, 'work', 'mutants')

ENV = dict(os.environ, PUB_HOSTED_URL='https://pub.dev',
           FLUTTER_STORAGE_BASE_URL='https://storage.googleapis.com')


def _onexc(func, path, exc):
    os.chmod(path, 0o666)
    try:
        func(path)
    except Exception:
        os.chmod(os.path.dirname(path), 0o777)
        func(path)


def prepare(name):
    d = os.path.join(WORK, name)
    if os.path.exists(d):
        shutil.rmtree(d, onexc=_onexc)
    shutil.copytree(BASE, d)
    for junk in ('.dart_tool', 'build'):
        j = os.path.join(d, junk)
        if os.path.exists(j):
            shutil.rmtree(j, onexc=_onexc)
    return d


def apply_patch(d):
    subprocess.run(['git', 'apply', '--whitespace=nowarn', PATCH], cwd=d, check=True)


def install_cases(d):
    os.makedirs(os.path.join(d, 'test', '_verify'), exist_ok=True)
    for f in os.listdir(CASES):
        if f.endswith('.dart'):
            shutil.copy(os.path.join(CASES, f), os.path.join(d, 'test', '_verify', f))


def edit(path, old, new):
    src = open(path, encoding='utf-8').read()
    assert old in src, (path, old[:60])
    open(path, 'w', encoding='utf-8', newline='\n').write(src.replace(old, new, 1))


def run(cmd, cwd):
    p = subprocess.run(cmd, cwd=cwd, capture_output=True, shell=True, env=ENV, timeout=600)
    out = p.stdout.decode('utf-8', 'replace') + p.stderr.decode('utf-8', 'replace')
    return p.returncode, out


def judge(d):
    rc1, o1 = run('flutter analyze --fatal-infos', d)
    rc2, o2 = run('flutter test --reporter expanded', d)
    fails = o2.count(' [E]')
    passed = (rc1 == 0 and rc2 == 0 and fails == 0)
    return passed, rc1, rc2, fails


MUTANTS = []


def mutant(name):
    def register(fn):
        MUTANTS.append((name, fn))
        return fn

    return register


@mutant('months ordered oldest first')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'month_group.dart'),
         'final keys = buckets.keys.toList()..sort((a, b) => b.compareTo(a));',
         'final keys = buckets.keys.toList()..sort();')


@mutant('months not sorted at all')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'month_group.dart'),
         'final keys = buckets.keys.toList()..sort((a, b) => b.compareTo(a));',
         'final keys = buckets.keys.toList();')


@mutant('records inside a month left in stored order')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'month_group.dart'),
         'items: List<CheckIn>.unmodifiable(_newestFirst(buckets[key]!)),',
         'items: List<CheckIn>.unmodifiable(buckets[key]!),')


@mutant('ties inside a month lose the input order')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'month_group.dart'),
         '      final byDate = items[b].date.compareTo(items[a].date);\n      return byDate != 0 ? byDate : a.compareTo(b);',
         '      return items[b].date.compareTo(items[a].date);')


@mutant('group items are mutable')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'month_group.dart'),
         'items: List<CheckIn>.unmodifiable(_newestFirst(buckets[key]!)),',
         'items: _newestFirst(buckets[key]!),')


@mutant('filter not shared: setFilterTag only remembers the tag, does not filter')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'state', 'app_state.dart'),
         '  List<CheckIn> get visibleCheckIns =>\n      AttendanceStats(checkIns).filter(tag: _filterTag == kAllTag ? null : _filterTag);',
         '  List<CheckIn> get visibleCheckIns => checkIns;')


@mutant('unknown tag treated as the all tag')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'state', 'app_state.dart'),
         'AttendanceStats(checkIns).filter(tag: _filterTag == kAllTag ? null : _filterTag)',
         'AttendanceStats(checkIns).filter(tag: _filterTag == kAllTag ? null : (_filterTag == \'cardio\' || _filterTag == \'strength\' || _filterTag == \'mobility\' ? _filterTag : null))')


@mutant('setFilterTag notifies even when the tag did not change')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'state', 'app_state.dart'),
         '    if (_filterTag == tag) {\n      return;\n    }\n    _filterTag = tag;',
         '    _filterTag = tag;')


@mutant('no filter bar in the Monthly tab (filter not shown shared)')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'ui', 'home_screen.dart'),
         '    final visible = state.visibleCheckIns;\n    final entries = _entries(visible);\n    return Column(\n      children: [\n        _FilterBar(state: state),',
         '    final visible = state.checkIns;\n    final entries = _entries(visible);\n    return Column(\n      children: [\n        const SizedBox(height: 8),')


@mutant('Monthly tab missing')
def _(d):
    edit(os.path.join(d, 'lib', 'src', 'ui', 'home_screen.dart'),
         "              NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Monthly'),\n",
         '')

results = []

d = prepare('reference')
apply_patch(d)
install_cases(d)
p, a, t, f = judge(d)
results.append(('reference change (expected PASS)', p, a, t, f))

d = prepare('no_change')
install_cases(d)
p, a, t, f = judge(d)
results.append(('initial workspace, change not done (expected FAIL)', p, a, t, f))

for name, fn in MUTANTS:
    d = prepare('m' + str(len(results)))
    apply_patch(d)
    fn(d)
    install_cases(d)
    p, a, t, f = judge(d)
    results.append((name + ' (expected FAIL)', p, a, t, f))

print()
for name, p, a, t, f in results:
    print(f'{"PASS" if p else "FAIL"} analyze_rc={a} test_rc={t} fails={f} | {name}')
json.dump(results, open(os.path.join(WORK, 'mutation_results.json'), 'w'), indent=1)
