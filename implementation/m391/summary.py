#!/usr/bin/env python3
# m391 (E-845): a points log summed up: per build and scenario the points thrown at, and those that left something; then each
# place of a build's leavings once.   summary.py <log> [places]
import sys, re, collections
rows = collections.OrderedDict(); places = collections.OrderedDict()
for l in open(sys.argv[1], errors='replace'):
    m = re.match(r'(\w+): points: (\w+) end: .*thrown (\d+), swallowed (\d+)', l)
    if m:
        continue
    m = re.match(r'(\w+): points: (\w+) (\d+) at (\d+): (.*?) \|\| (.*)', l)
    if m:
        b, s, _, _, w, st = m.groups(); r = rows.setdefault((b, s), collections.Counter())
        kinds = []
        if 'SWALLOWED' in w: r['swallowed'] += 1
        if 'NO END' in w: kinds.append('hang')
        if re.search(r'(the call|again[^:]*|a fresh use here): (?!NO END)', w): kinds.append('wrong')
        if 'state ' in w: kinds.append('state')
        for k in kinds: r[k] += 1
        if kinds: r['bad'] += 1
        elif 'SWALLOWED' not in w: r['?'] += 1
        if kinds:
            fr = [f.split('<')[0] for f in st.split(' | ')]
            fr = [f for f in fr if not re.match(r'jl_gc_|_jl_mutex|:-1|\?', f)] or fr
            places.setdefault((b, s, re.sub(r'raised (\w+).*?(?=;|$)', r'raised \1', w)[:150], ' < '.join(fr[:3])), []).append(1)
        continue
    m = re.match(r'(\w+): points: (\w+) \d+: exit (.*)', l)
    if m: rows.setdefault(m.groups()[:2], collections.Counter())['died'] += 1; places.setdefault((m[1], m[2], 'DIED ' + m[3][:200], ''), []).append(1)
    if 'not reached' in l:
        m = re.match(r'(\w+): points: (\w+)', l); rows.setdefault(m.groups(), collections.Counter())['notreached'] += 1
for l in open(sys.argv[1].replace('.log', '.tot')) if False else []: pass
tot = collections.Counter()
for l in open(sys.argv[1], errors='replace'):
    m = re.match(r'(\w+): points: (\w+) total (\d+)', l)
    if m: tot[m.group(1, 2)] += int(m[3])
print(f"{'build':8} {'scenario':8} {'points':>6} {'swallowed':>9} {'wrong':>6} {'hang':>5} {'state':>6} {'any left':>8} {'died':>5} {'missed':>6}")
for k in dict.fromkeys(list(tot) + list(rows)):
    r = rows.get(k, collections.Counter())
    print(f"{k[0]:8} {k[1]:8} {tot[k]:6} {r['swallowed']:9} {r['wrong']:6} {r['hang']:5} {r['state']:6} {r['bad']:8} {r['died']:5} {r['notreached']:6}")
if len(sys.argv) > 2:
    for (b, s, w, st), n in places.items(): print(f"{b} {s} x{len(n)}: {w} || {st}")
