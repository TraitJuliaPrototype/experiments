# changes.py : changes.tsv counted by package and kind, and the F rows by cause.
import csv, os, collections as C
r = list(csv.DictReader(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'changes.tsv')), delimiter='\t'))
t = C.Counter(); c = C.Counter()
for x in r: t[x['package'], x['kind']] += int(x['n']); t['all', x['kind']] += int(x['n']); c[x['kind'], x['cause']] += int(x['n'])
print('| Package | D | R | A | F | S | L | F / (D + R) |\n|---|---|---|---|---|---|---|---|')
for p in ['Uncertain', 'RingBuffers', 'SortedMaps', 'Numerics', 'TextTables', 'Lab', 'all']:
    print('|', p, '|', ' | '.join(str(t[p, k]) for k in 'DRAFSL'), '|', f"{t[p, 'F'] / (t[p, 'D'] + t[p, 'R']):.2f} |")
for k in 'FAL':
    print(f'\n{k} by cause:'); [print('-', n, cause) for (kk, cause), n in c.most_common() if kk == k]
v = c['F', 'vocabulary']; dr = t['all', 'D'] + t['all', 'R']
print(f"\nF / (D + R): {t['all', 'F'] / dr:.2f}; without the {v} rewrites for an operation the traits do not list: {(t['all', 'F'] - v) / dr:.2f}")
