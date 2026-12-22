# ne8b: the table's verdict line.   python3 verdict.py <log> <expect.txt>
# expect.txt: `<case> stricter|noanswer <why>`: the only cases that may be stricter than a fresh check or have no answer.
import re, sys
ex = {}
for l in open(sys.argv[2]):
    if l.strip() and l[0] != '#': a = l.split(None, 2); ex[a[0]] = a[1]
n = dict(wrong=[], held=[], stricter=[], noanswer=[], same=[], again=[], unsure=[])
for l in open(sys.argv[1]):
    m = re.match(r'case (\S+)\s*\| (.*)', l)
    if not m: continue
    c, r = m.groups()
    k = ('noanswer' if r.startswith('no answer') else 'wrong' if 'WRONG ACC' in r else 'held' if 'PASS HELD' in r else 'stricter' if '| stricter' in r else 'same')
    n[k].append(c)
    if c.startswith('none-') and '(0 again' not in r and k != 'noanswer': n['again'].append(c)
    if 'not sure' in r: n['unsure'].append(c)
bad = n['wrong'] + n['held'] + [c for k in ('stricter', 'noanswer') for c in n[k] if ex.get(c) != k]
for k, t in (('wrong', 'wrong acceptances'), ('held', 'passes held wrongly'), ('stricter', 'stricter than a fresh check'), ('noanswer', 'no answer'), ('again', 'checked again with no change'), ('unsure', 'an entry not sure')):
    print(f'{t}: {len(n[k])} {" ".join(n[k])}')
print(f'same: {len(n["same"])} of {sum(len(n[k]) for k in ("wrong","held","stricter","noanswer","same"))} cases')
text = open(sys.argv[1], errors='replace').read()   # (the engine's own errors hide behind "not yet": the two are looked for)
bad += [w for w in ('workload failed', 'the pass raised UndefVarError', 'the pass raised MethodError') if w in text]
print('VERDICT: ' + ('PASS' if not bad else 'FAIL ' + ' '.join(bad)))
sys.exit(bool(bad))
