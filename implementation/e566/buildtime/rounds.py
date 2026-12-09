#!/usr/bin/env python3
"""W-191 build time: summarize the closed build's report of its rounds (JULIA_CLOSED_BUILD_REPORT=1 on a tree with
`closed_round_report`) from a build log.

    python3 rounds.py <build log> [methods per round]

Prints, per round: the times of its compile and of the read of its code, its instances, how many it inferred, the
sets that grew; the new members of each grown set by their type's name; the flows from a type's place (a value
whose site the build did not follow, counted as every value of its type) on the new members' paths, with their
counts and the statements: the pattern of open issue 269's runaway (every instance of it in the log). Then the
methods with the most instances in each round, and the verifier's and the object step's times.
"""
import re, sys
from collections import Counter, defaultdict

log = sys.argv[1]
top = int(sys.argv[2]) if len(sys.argv) > 2 else 10
rounds = []
cur = None
grew = None
newby = defaultdict(Counter)
wide = defaultdict(list)
methods = defaultdict(list)
tail = []
for line in open(log, errors='replace'):
    line = line.rstrip('\n')
    m = re.match(r'closed round (\d+): compile (\S+) ms, note (\S+) ms; instances (\d+), inferred (\d+), noted at a split (\d+)', line)
    if m:
        r = int(m.group(1))
        conv = lambda s: int(s, 16) if s.startswith('0x') else int(s)
        cur = dict(r=r, compile=conv(m.group(2)), note=conv(m.group(3)), inst=int(m.group(4)), inferred=int(m.group(5)),
                   noted=int(m.group(6)), grew=[], ended='')
        rounds.append(cur); grew = None
        continue
    if cur is None:
        continue
    m = re.match(r'  grew: (.*) (\d+) -> (\d+)$', line)
    if m:
        grew = m.group(1)
        cur['grew'].append(f'{m.group(1)} {m.group(2)}->{m.group(3)}')
        continue
    m = re.match(r'    new: (.*)$', line)
    if m and grew:
        newby[(cur['r'], grew)][re.sub(r'\{.*', '', m.group(1))] += 1
        continue
    m = re.match(r'    from a type\'s place: (\d+) new members through (.*?) in (.*)$', line)
    if m:
        wide[cur['r']].append([int(m.group(1)), m.group(2), m.group(3)[:160], []])
        continue
    m = re.match(r'           unfollowed: (.*)$', line)
    if m and wide[cur['r']]:
        wide[cur['r']][-1][3].append(m.group(1)[:160])
        continue
    m = re.match(r'  ended: (.*)$', line)
    if m:
        cur['ended'] = m.group(1); grew = None
        continue
    m = re.match(r'  (\d+)  (.*)$', line)
    if m and not cur['ended']:
        if len(methods[cur['r']]) < top:
            methods[cur['r']].append((int(m.group(1)), m.group(2)[:150]))
        continue
    if line.startswith('closed build: verifier') or line.startswith('object:') or line.startswith('closed build:'):
        tail.append(line)

print('| round | compile s | read s | instances | inferred | noted | grew | ended |')
print('|---|---|---|---|---|---|---|---|')
for c in rounds:
    print(f"| {c['r']} | {c['compile']/1000:.1f} | {c['note']/1000:.1f} | {c['inst']} | {c['inferred']} | {c['noted']} | "
          f"{'; '.join(c['grew'])} | {c['ended']} |")
for (r, X), cnt in sorted(newby.items()):
    print(f'round {r}, new members of {X} (first 60 shown in the log), by type name: ' +
          ', '.join(f'{k} {v}' for k, v in cnt.most_common()))
for r, ws in sorted(wide.items()):
    for n, P, site, sts in ws:
        print(f'round {r}: {n} new members through the place {P} in {site}')
        for s in sts[:4]:
            print(f'      unfollowed: {s}')
for r, ms in sorted(methods.items()):
    print(f'round {r}, methods with the most instances:')
    for n, m in ms:
        print(f'  {n:6d}  {m}')
for t in tail:
    print(t)
