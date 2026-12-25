#!/usr/bin/env python3
# path.py <report> <set> [<source>]: from a build's report (JULIA_CLOSED_BUILD_REPORT=1), the shortest chain of flows from a place to a set's place, each with the instance that made it
import re, sys, collections
flows = collections.defaultdict(list)
for l in open(sys.argv[1], errors='replace'):
    m = re.match(r'\s*flow: (.*?) -> (.*?)(?:   \(in (.*)\))?$', l.rstrip('\n'))
    if m: flows[m[2]].append((m[1], m[3]))
P = sys.argv[2]; src = sys.argv[3] if len(sys.argv) > 3 else None
seen = {P: None}; q = collections.deque([P])
while q:
    x = q.popleft()
    if src and x == src:
        while seen[x]: y, why = seen[x]; print('  ', x[:200], '\n      ->', y[:200], '\n         in', (why or '')[:300]); x = y
        break
    for s, why in flows.get(x, []):
        if s not in seen: seen[s] = (x, why); q.append(s)
else:
    print(len(seen), 'places reach', P); [print('  ', x[:220]) for x in list(seen)[:60]]
