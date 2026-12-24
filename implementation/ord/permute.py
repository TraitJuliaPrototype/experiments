# permute.py <dir> <arm…>: which answers differ by the order. A line per caller or instance with more than one answer; `alone`: the call inferred in a session of its own.
import sys, glob, collections, re
d = sys.argv[1]
for a in sys.argv[2:]:
    ans = collections.defaultdict(lambda: collections.defaultdict(list)); runs = sorted(glob.glob(f'{d}/{a}-[0-9]')) + sorted(glob.glob(f'{d}/{a}-alone-*[0-9]'))
    n = 0
    for f in runs:
        for l in open(f, errors='replace'):
            if l[:5] in ('CALL ', 'INST '):
                k, v = l.rstrip('\n').split('\t', 1); ans[re.sub(r'#\d+', '#', k)][v].append(f.rsplit('-', 1)[1] if 'alone' not in f else 'alone')
    bad = {k: v for k, v in ans.items() if len(v) > 1}
    print(f'ARM {a}: {len(runs)} sessions, {len(ans)} callers and instances, {len(bad)} with more than one answer ({sum(k.startswith("CALL") for k in bad)} of the 30 callers); '
          f'left to dispatch in some order: {sum(any(x.endswith("false)") for x in v) for v in ans.values())}')
    for k, v in sorted(bad.items()): print('  ', k[:170], ' | '.join(f'{x} in {len(r)}' for x, r in v.items())[:260])
