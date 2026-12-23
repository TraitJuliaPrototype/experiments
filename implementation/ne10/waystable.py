#!/usr/bin/env python3
# ne10: the table of the README from two logs of ways.jl: waystable.py <before.log>[,<the cells a timer's error garbled in it>] <after.log>
import re, sys
from collections import OrderedDict
def read(f):
    d = OrderedDict()
    for l in (l for g in f.split(',') for l in open(g, errors='replace')):
        m = re.match(r'(\S+/\S+) +(refuse|pass|gap|any) +(pass|refused|not yet|ERROR) +(-|returns|raises \S+) ', l)
        if m: d[m[1]] = (m[2], m[3], m[4])
    return d
b, a = read(sys.argv[1]), read(sys.argv[2])
def say(want, got, run):
    if got == 'pass': return '**passes**' if want == 'refuse' else 'passes'
    return {'refused': 'refused', 'not yet': 'not yet', 'ERROR': 'error'}[got] + (' (**right code**)' if want == 'pass' else ' (a limit)' if want == 'gap' else '')
cols = ['own-bad', 'own', 'dep-unread', 'dep', 'plain', 'julia']
W = OrderedDict()
for k in a:
    w, c = k.split('/', 1); W.setdefault(w, OrderedDict())[c] = k
def cell(k):
    x, y = say(*b[k]) if k in b else '?', say(*a[k])
    return x if x == y else f'{x} → {y}'
print('| Way | ' + ' | '.join(cols) + ' |\n|---|' + '---|' * len(cols))
for w, d in W.items(): print(f'| `{w}` | ' + ' | '.join(cell(d[c]) if c in d else '' for c in cols) + ' |' + ('' if all(c in cols for c in d) else '  ' + str([c for c in d if c not in cols])))
