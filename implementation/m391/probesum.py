#!/usr/bin/env python3
# m391 (E-846): the random probes' logs summed up: a row per program, its arguments and build.   probesum.py <log>...
import sys, re, collections
rows = collections.OrderedDict()
for f in sys.argv[1:]:
    head = b = None; th = '?'
    for l in open(f, errors='replace'):
        m = re.match(r'# (intr\S*) (.*?) \|.* -t (\S+)', l)
        if m: head = f"{m[1]} {m[2]} (-t {m[3]})"; continue
        m = re.match(r'(\w+) (\d+): (.*)', l)
        if not m or not head: continue
        b, k, t = m.groups(); r = rows.setdefault((head, b), collections.defaultdict(set)); r['n'].add(k)
        if re.search(r'NOT DONE|NOT END', t): r['hang'].add(k)
        if re.match(r'exit (?!0$)', t): r['exit ' + t.split()[1]].add(k)
        if re.search(r'signal 11|egmentation', t): r['crash'].add(k)
        if any(int(x) for x in re.findall(r'wrong (?:meanwhile )?(\d+)', t)): r['wrong'].add(k)
        if re.search(r'counts after[^\[]*\[', t) and any(int(x) for x in re.search(r'counts after[^\[]*\[([\d, ]*)\]', t)[1].split(', ')): r['left'].add(k)
        if 'Force' in t: r['forced'].add(k)
        for x in re.findall(r'(?:taken|interrupted) (\d+)', t): r['taken'].add((k, int(x)))
print(f"{'probe':34} {'build':8} {'procs':>5} {'taken':>7} {'wrong':>5} {'hang':>5} {'left':>5} {'crash':>5} {'forced':>6}  other exits")
for (h, b), r in rows.items():
    print(f"{h:34} {b:8} {len(r['n']):5} {sum(x for _, x in r['taken']):7} {len(r['wrong']):5} {len(r['hang']):5} {len(r['left']):5} {len(r['crash']):5} {len(r['forced']):6}  " + ', '.join(f"{k} ×{len(v)}" for k, v in r.items() if k.startswith('exit')))
