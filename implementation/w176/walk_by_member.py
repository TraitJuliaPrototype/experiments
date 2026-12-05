# Joins walk_by_member.jl's memberships (stdout, in activation order) with the runtime's membership log (stderr,
# one line per walk, cumulative counters): the replays of each class.   python3 walk_by_member.py <out> <log>
import re, sys, collections
ms = [l.rstrip('\n').split('\t') for l in open(sys.argv[1]) if l.startswith('M\t')]
lines = open(sys.argv[2], errors='replace').read().split('=== START', 1)[1].split('=== END')[0].splitlines()
reps = [int(m.group(1)) for l in lines for m in [re.search(r'replays=(\d+)', l)] if m and l.startswith('membership ')]
print(f"memberships listed {len(ms)}, walks logged {len(reps)}")
first = None
# cumulative: the first walk's own count is its counter less the counter before the load, unknown here: take the
# difference to the previous line, and for the first line the smallest difference seen (a lower bound)
diffs = [b - a for a, b in zip(reps, reps[1:])]
per = [min(diffs) if diffs else 0] + diffs
n = min(len(ms), len(per))
by = collections.defaultdict(lambda: [0, 0]); decl = collections.defaultdict(lambda: [0, 0])
for (_, cls, d, S, X), r in zip(ms[:n], per[:n]):
    by[cls][0] += 1; by[cls][1] += r
    decl[(cls, d)][0] += 1; decl[(cls, d)][1] += r
tot = sum(v[1] for v in by.values())
for cls, (c, r) in sorted(by.items(), key=lambda x: -x[1][1]):
    print(f"  {cls:10s} {c:4d} memberships {r:6d} replays ({100*r/max(tot,1):.0f} %)")
print("by declarer:")
for (cls, d), (c, r) in sorted(decl.items(), key=lambda x: -x[1][1])[:12]:
    print(f"  {cls:10s} {d:40s} {c:4d} {r:6d}")
