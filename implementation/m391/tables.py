#!/usr/bin/env python3
# m391: the README's tables from the logs.   tables.py > <file>   (summary.py, probesum.py, soon.log, cost.log)
import subprocess, re, os, collections
os.chdir(os.path.dirname(os.path.abspath(__file__)))
def out(*a): return subprocess.run(['python3', *a], capture_output=True, text=True).stdout.splitlines()[1:]
rows = {}
for f in ('points-next', 'points-vanilla', 'points-pblock', 'points-fix'):
    for l in out('summary.py', f'logs/{f}.log'):
        w = l.split()
        rows.setdefault(w[1], {})[w[0]] = (w[2:], f)
def cell(r):
    if r is None: return '–'
    (p, sw, wr, ha, st, any_, died, *_), f = r
    x = [f'{n} {t}' for n, t in ((sw, 'swallowed'), (wr, 'wrong'), (ha, 'hang'), (st, 'state left'), (died, 'died')) if n != '0']
    return f"{p}: " + (', '.join(x) if x else '**0**')
print('| Scenario | v1.13.2 | `next` | `fix` |\n|---|---|---|---|')
for s in ('block', 'func', 'pass', 'refl', 'gen', 'decl', 'plain', 'prefl', 'pblock'):
    r = rows[s]; print(f"| `{s}` | {cell(r.get('vanilla'))} | {cell(r.get('next'))} | {cell(r.get('fix'))} |")
print('\nEach cell: the points thrown at, then what they left. Logs: `points-next`, `points-vanilla`, `points-pblock` (its `next` is `89d9f2c4a3`), `points-fix`. `prefl` on `next` was stopped early: nearly every point hangs.\n')
R = collections.OrderedDict()
for f in ('intr3-next', 'intr3-fix', 'intr3-two-threads', 'intr2-next', 'intr2-fix', 'intr2-one-thread', 'intr4-next', 'intr4-fix', 'intr4-control', 'intr'):
    for l in out('probesum.py', f'logs/{f}.log'):
        m = re.match(r'(intr\S*) (.*?) ?(?:state )?\(-t (\S+)\)\s+(\w+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s*(.*)', l)
        R.setdefault((m[1], m[2], m[3]), {})[m[4]] = (m[5], m[6], m[7], m[8], m[9], m[10], m[12], f)
print('| Program | Threads | `next`: interrupts; processes wrong, that hang, of | `fix`: the same | Logs |\n|---|---|---|---|---|')
for (p, a, t), r in R.items():
    c = lambda b: '–' if b not in r else f"{int(r[b][1]):,}; {r[b][2]}, {r[b][3]} of {r[b][0]}" + (f" ({r[b][5]} crash)" if r[b][5] != '0' else '') + (f" ({r[b][6]})" if r[b][6] else '')
    print(f"| `{p} {a}` | {t} | {c('next')} | {c('fix')} | {', '.join(sorted({'`' + x[7] + '`' for x in r.values()}))} |")
D = collections.defaultdict(list); case = None
for l in open('logs/soon.log'):
    m = re.match(r'(\w+) \d+: soon: (\w+) (once|more): ends ([\d.]+) s after the first signal, (.*)', l)
    if m: D[m[2], m[1], m[3]].append((float(m[4]), m[5]))
def c(k):
    v = sorted(D[k]); return f"{v[len(v)//2][0]:.2f}" + (' (its value: swallowed)' if 'its value' in v[0][1] else '') if v else '?'
print('\n| The call | `next`, once | `fix`, once | `fix`, more |\n|---|---|---|---|')
for k, t in (('inference', 'one long inference'), ('reflection', 'one long inference by reflection'), ('check', 'one long check of a member'), ('spin', 'a check whose hook computes for 3 s'), ('sleep', 'a check whose hook sleeps for 3 s'), ('wait', "waiting for another task's check"), ('init', '`using` a package whose `__init__` takes 3 s')):
    print(f"| {t} | {c((k, 'next', 'once'))} | {c((k, 'fix', 'once'))} | {c((k, 'fix', 'more'))} |")
print('\n| | `next` | `fix` | |\n|---|---|---|---|')
for l in (l for i in (1, 2) for l in open(f'logs/cost-turn{i}.log')):
    m = re.match(r'(\S.*?)\s+next\s+([\d.]+) (\[.*?\])\s+fix\s+([\d.]+) (\[.*?\]) (\S+) %', l)
    if m: print(f"| {m[1]} | {m[2]} {m[3]} | {m[4]} {m[5]} | {m[6]} % |")
