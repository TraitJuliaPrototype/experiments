#!/usr/bin/env python3
"""The pattern of W-187's finding (Revise's watch_manifest; gate n66_vararg_builtins): code the design added to the
compiler reads a call's argument types by position (`argtypes[i]`), where a call through `_apply` gives a list that
ends in a `Vararg`. Widening it is an internal error of inference. This lists, per function the design added to or
changed in `Compiler/src` against vanilla v1.13.2, each positional read of `argtypes`, and whether the function
guards against a `Vararg` (`isvarargtype`, `unwrapva`) before the read or on the two lines after it. An open read is
to be looked at, not a fault: a list the code built itself, or a reader that takes a `Vararg`, is safe.
    python3 experiments/implementation/audit/vararg_argtypes.py [julia tree] [vanilla commit]
"""
import re, subprocess, sys
tree = sys.argv[1] if len(sys.argv) > 1 else 'julia-next'
base = sys.argv[2] if len(sys.argv) > 2 else '45b6d15e34'
diff = subprocess.run(['git', '-C', tree, 'diff', '-U0', base, '--', 'Compiler/src'], capture_output=True, text=True).stdout
added = {}   # file -> set of added line numbers
f = None
for line in diff.splitlines():
    if line.startswith('+++ b/'):
        f = line[6:]; added.setdefault(f, set())
    m = re.match(r'@@ -\S+ \+(\d+)(?:,(\d+))? @@', line)
    if m and f:
        start, n = int(m.group(1)), int(m.group(2) or 1)
        added[f].update(range(start, start + n))
open_n = guarded = 0
for f, lines in sorted(added.items()):
    src = open(f'{tree}/{f}').read().splitlines()
    for i in sorted(lines):
        if i - 1 >= len(src): continue
        s = src[i - 1]
        if not re.search(r'argtypes\[(\d+|i|end|k|j)\]', s): continue
        # the enclosing function: the nearest `function` line above, and its text up to this line
        j = i - 1
        while j >= 0 and not re.match(r'\s*(@\w+\s+)*function\b|\s*\w+\(.*\)\s*=', src[j]): j -= 1
        body = '\n'.join(src[j:i + 2])   # and the two lines after the read, where a loop tests it
        ok = 'isvarargtype' in body or 'unwrapva' in body
        guarded += ok; open_n += (not ok)
        print(('guarded ' if ok else 'OPEN    ') + f'{f}:{i}: {s.strip()[:110]}')
print(f'positional reads of argtypes in the design\'s code: {guarded + open_n}, guarded {guarded}, open {open_n}')
