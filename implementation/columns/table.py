# The lines of table.jl as tables.   python3 -I table.py <log> [full]
import sys
from collections import Counter, OrderedDict
rows = [l.rstrip('\n').split('\t')[1:] for l in open(sys.argv[1]) if l.startswith('T\t')]
rules = list(OrderedDict.fromkeys(r[2] for r in rows)); cols = list(OrderedDict.fromkeys(r[0] for r in rows)); fns = list(OrderedDict.fromkeys(r[1] for r in rows))
at = {tuple(r[:3]): r[3:] for r in rows}
sign = {'right': '+', 'raises': '!', 'WRONG': 'W', 'lost': '-', 'stopped': '·'}
def cell(v): s = sign[v[0]]; return s + {'bound': 'b', 'build': 'n'}.get(v[1], '')
print('+ right, ! taken and raises (v1.13.2 raises too), W taken and wrong, - a right call lost, · refused and v1.13.2 raises; b: by the bound, so today too; n: the line of a checked caller does not build\n')
for r in rules:
    print(f'rule {r}\n{"":26}' + ' '.join(f'{f[:8]:8}' for f in fns))
    for c in cols: print(f'{c:26}' + ' '.join(f'{cell(at[c, f, r]):8}' for f in fns))
    print()
print('| rule | taken and right | taken and raises | taken and wrong | lost by the rule | lost by the bound | does not build | stopped by the rule | stopped by the bound |\n' + '|---' * 9 + '|')
for r in rules:
    n = Counter((v[0], v[1]) for k, v in at.items() if k[2] == r)
    print(f"| {r} | {n['right', '']} | {n['raises', '']} | {n['WRONG', '']} | {n['lost', 'rule']} | {n['lost', 'bound']} | {n['lost', 'build']} | {n['stopped', 'rule']} | {n['stopped', 'bound']} |")
if len(sys.argv) > 2:
    for k, v in at.items():
        if v[0] in ('WRONG', 'lost') and v[1] != 'bound' or v[0] == 'raises': print('\t'.join(k), *v, sep='\t')
