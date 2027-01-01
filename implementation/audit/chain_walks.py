#!/usr/bin/env python3
"""The chain walks: every place in a Julia tree that steps along a type's declared supertypes, or takes `a <: b && b <: a` for "the same type".
Such code is right only while `a <: B` means "B is on a's declared chain". A membership breaks that (compiler 4.5, 4.9): the walk may not end.
    python3 chain_walks.py <julia tree> [--all]      seconds; exit 1 if a place has no verdict in chain_walks.tsv
Without --all it prints the tallies and what has no verdict (new or changed lines). A verdict is by file and text of the line, not its number."""
import re, subprocess, sys, os
tree, H = sys.argv[1], os.path.dirname(os.path.abspath(__file__))
files = subprocess.run(['git', '-C', tree, 'ls-files', 'base/*.jl', 'Compiler/src/*.jl', 'stdlib/*/src/*.jl', 'src/*.c', 'src/*.cpp', 'src/*.h'], capture_output=True, text=True, check=True).stdout.split()
step = re.compile(r'(\b\w+) = (?:\(\w+\*\)\(*(?:\(\w+\*\))?)?(?:\w+ == jl_any_type \? NULL : |value \? NULL : )?(?:\1(?:\.super|\)?->super)\b|supertype\(\1\)|getfield\(\1, :super\))|supertypes\(S\)\.\.\.')
both = re.compile(r'([\w.]+) <: ([\w.]+) && \2 <: \1\b|[\w⊑]+\([^()]*?(\w+), (\w+)\) && [\w⊑]+\([^()]*?\4, \3\)')
asked = re.compile(r'<:|⊑|jl_subtype\(|subtype_declared|covers')
found = []
for f in files:
    for n, l in enumerate(open(os.path.join(tree, f), encoding='utf-8'), 1):
        t = ' '.join(l.split())
        if t.startswith(('#', '//', '*')): continue
        if step.search(t) or (both.search(t) and asked.search(t)): found.append((f, n, t))
verdicts = {}
for l in open(os.path.join(H, 'chain_walks.tsv'), encoding='utf-8'):
    if l.strip() and not l.startswith('#'):
        f, t, v = l.rstrip('\n').split('\t'); verdicts[f, t] = v
tally, new = {}, 0
for f, n, t in found:
    v = verdicts.get((f, t)); k = (v or 'NO VERDICT').split(':')[0]; tally[k] = tally.get(k, 0) + 1
    if v is None: new += 1
    if v is None or '--all' in sys.argv: print(f'{f}:{n}\t{t[:130]}\t{v or "NO VERDICT"}')
gone = set(verdicts) - {(f, t) for f, _, t in found}
print(f'{len(found)} places:', ', '.join(f'{k} {c}' for k, c in sorted(tally.items())), f'; {len(gone)} verdicts name a line that is gone')
sys.exit(new > 0)
