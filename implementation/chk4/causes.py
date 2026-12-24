# path.sh's log: how many entries have each fault, the types and places left out.   causes.py <log> [module] [min]
import sys, re, collections
mod = sys.argv[2] if len(sys.argv) > 2 else ''; least = int(sys.argv[3]) if len(sys.argv) > 3 else 1
n = collections.defaultdict(set); ex = {}; cur = None
def norm(k, s):
    s = re.sub(r'TraitWorld\.|TraitTables\.TableCore\.|TraitCSV\.CSVCore\.|TraitMakie\.PlotCore\.|ODECore\.', '', s)
    s = re.sub(r'(StandIns\.)?Opaque(Bits)?(\{\d+\}|_\w+)', 'S', s)
    s = re.sub(r'#\d+(#\w*)*', '#', s)
    return k + ': ' + s
for l in open(sys.argv[1]):
    c = l.rstrip('\n').split('\t')
    if c[0] == 'V': cur = (c[1], c[2], c[4]) if c[3] != 'pass' and (not mod or c[1] == mod) else None
    elif c[0] == 'F' and cur: x = norm(c[1], c[3])[:200]; n[x].add(cur); ex.setdefault(x, c[2])
for x, s in sorted(n.items(), key=lambda p: -len(p[1])):
    if len(s) >= least: print(len(s), ex[x], x)
