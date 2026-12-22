# ne8b: the table's verdict line.   python3 verdict.py <log> <expect.txt>
# expect.txt, a line per case that may differ from a fresh check, and only as it says:
#     <case> stricter <why>
#     <case> known <finding>                      a wrong acceptance or a pass held wrongly that the finding records
#     <case> noanswer <package> | <text>          the package is refused at its own check, and the refusal says <text>
import re, sys
ex = {}
for l in open(sys.argv[2]):
    if l.strip() and l[0] != '#': a = l.rstrip('\n').split(None, 2); ex[a[0]] = (a[1], a[2])
text = open(sys.argv[1], errors='replace').read()
n = dict(wrong=[], held=[], known=[], stricter=[], noanswer=[], same=[], again=[], unsure=[])
bad = []
cur = None; said = {}                                 # a case with no answer => the refusals its output holds
for l in text.split('\n'):
    if l.startswith('    refusal: ') and cur: said[cur].append(l); continue
    m = re.match(r'case (\S+)\s*\| (.*)', l); cur = None
    if not m: continue
    c, r = m.groups()
    k = ('noanswer' if r.startswith('no answer') else 'wrong' if 'WRONG ACC' in r else 'held' if 'PASS HELD' in r else 'stricter' if '| stricter' in r else 'same')
    if k == 'noanswer': cur = c; said[c] = []
    if k in ('wrong', 'held') and ex.get(c, ('',))[0] == 'known': k = 'known'
    n[k].append(c)
    if ex.get(c, (k,))[0] != k: bad.append(c + '(expected-' + ex[c][0] + ')')   # (also a known one that is right now: its line goes)
    elif k in ('wrong', 'held', 'stricter', 'noanswer') and c not in ex: bad.append(c)
    if c.startswith('none-') and '(0 again' not in r and k != 'noanswer': n['again'].append(c)
    if 'not sure' in r: n['unsure'].append(c)
for c, rs in said.items():
    if ex.get(c, ('',))[0] == 'noanswer':
        p, t = ex[c][1].split(' | ', 1)
        if not (any('the bounds check of ' + p + ' refused' in x for x in rs) and any(t in x for x in rs)): bad.append(c + '(not-its-refusal)')
for k, t in (('wrong', 'wrong acceptances'), ('held', 'passes held wrongly'), ('known', 'the same, of a recorded finding'), ('stricter', 'stricter than a fresh check'),
             ('noanswer', 'no answer'), ('again', 'checked again with no change'), ('unsure', 'an entry not sure')):
    print(f'{t}: {len(n[k])} {" ".join(n[k])}')
print(f'same: {len(n["same"])} of {sum(len(n[k]) for k in ("wrong","held","known","stricter","noanswer","same"))} cases')
# (the engine's own errors hide behind "not yet": they are looked for)
bad += [w.replace(' ', '-') for w in ('workload failed', 'the pass raised') if w in text]
print('VERDICT: ' + ('PASS' if not bad else 'FAIL ' + ' '.join(bad)))
sys.exit(bool(bad))
