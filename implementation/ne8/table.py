# ne8: the probe table from the arms' logs (probe-<arm>-<label>.log): per case the answer; "/n" the entries checked
# again; "ny" where the module's first fault is "not yet".
#     python3 table.py <label>
import re, sys, os
H = os.path.dirname(os.path.abspath(__file__)); lab = sys.argv[1]
arms = ['image', 'source', 'before', 'present', 'presentsource']; r = {}
for a in arms:
    f = f'{H}/logs/probe-{a}-{lab}.log'
    for l in (open(f).read().split('\n') if os.path.exists(f) else []):
        m = re.match(r'case (\S+)\s*\| (.*?) \| (\S+)(.*)', l)
        if not m: continue
        k = m[1] + ('(after)' if (m[1], a) in r else '')
        g = re.search(r'again: (\d+)', l)
        r[(k, a)] = m[3] + ('/' + g[1] if g and g[1] != '0' else '') + (' ny' if re.search(r'd: notyet', m[4][:170]) else '')
print('case'.ljust(16), *[a.ljust(14) for a in arms])
for k in sorted({k for k, _ in r}): print(k.ljust(16), *[r.get((k, a), '-').ljust(14) for a in arms])
