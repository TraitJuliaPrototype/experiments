# Each entry that does not pass, with its distinct faults.   faults.py <log> [name…]
import sys, collections
seen = collections.OrderedDict(); cur = None
for l in open(sys.argv[1]):
    c = l.rstrip('\n').split('\t')
    if c[0] == 'V': cur = (c[1], c[2], c[3], c[4], c[5]); seen[cur] = []
    elif c[0] == 'F' and cur: seen[cur].append(f'{c[2]} {c[1]}: {c[3]}')
for e, fs in seen.items():
    if e[2] == 'pass' or (sys.argv[2:] and e[3] not in sys.argv[2:]): continue
    print(f'## {e[1]} {e[3]} [{e[2]}] ({e[4][:200]})  faults {len(set(fs))}')
    for f in list(dict.fromkeys(fs))[:int(__import__("os").environ.get("N", 6))]: print('    -', f[:int(__import__("os").environ.get("L", 330))])
