# formal_diff.py <run of the head before> <run of the stage> [<word>]: two runs of formal.sh compare with DETAIL=1 (<scratch>/formal-<arm>/runs/seed<n>), disagreement by
# disagreement: how often each kind, what changed at one definition, and the definitions that the stage alone refuses, or whose new kind holds the word
import sys, glob, collections
def rows(d):
    r = {}
    for f in glob.glob(d + '/*.out'):
        for l in open(f, errors='replace'):
            if l.startswith('DETAIL\t'): p = l.rstrip('\n').split('\t'); r[tuple(p[1:5])] = p[5:]
    return r
b, n = rows(sys.argv[1]), rows(sys.argv[2]); word = sys.argv[3] if len(sys.argv) > 3 else None
kb, kn = (collections.Counter(k[3] for k in r if not k[3].startswith('tool')) for r in (b, n))
print('before  stage  kind')
for k in sorted(set(kb) | set(kn)): print(f'{kb[k]:6} {kn[k]:6}  {k}')
pb, pn = ({k[:3]: k[3] for k in r if not k[3].startswith('tool')} for r in (b, n))
c = collections.Counter((pb.get(k, 'agree'), pn.get(k, 'agree')) for k in set(pb) | set(pn) if pb.get(k) != pn.get(k))
print('\nchanged at one definition:')
for (x, y), m in sorted(c.items(), key=lambda t: (-t[1], t[0])): print(f'{m:6}  {x}  ->  {y}')
print('\nwhere the two agreed before:')
for k in sorted(pn):
    if (word in pn[k] if word else k not in pb): print(f'  {k[0]}, {pn[k]}\n     ', *n[(*k, pn[k])][:1], '\n      build:', n[(*k, pn[k])][1][:260])
