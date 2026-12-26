# entries.py <checkpoint's logs> <this stage's logs>: by entry (module, method, its number among those of one name): what the checkpoint passed with reading and not without, and what passes without reading now
import sys, glob, gzip, collections
def load(d, v):
    out = {}
    for f in glob.glob(f"{d}/*-{v}-*.log*"):
        k = collections.Counter()
        for l in (gzip.open(f, 'rt', errors='replace') if f.endswith('.gz') else open(f, errors='replace')):
            p = l.rstrip('\n').split('\t')
            if p[0] == 'V':
                n = (p[1], p[4]); k[n] += 1; out[n + (k[n],)] = (p[3], p[2])
    return out
a, b = sys.argv[1:3]
cr, cn, r, n = load(a, 'read'), load(a, 'noread'), load(b, 'read'), load(b, 'noread')
cnt = lambda d: sum(v[0] == 'pass' for v in d.values())
print("checkpoint: entries", len(cr), "read", cnt(cr), "noread", cnt(cn), "| now: entries", len(r), "read", cnt(r), "noread", cnt(n))
P = lambda d: collections.Counter(k[:2] for k, v in d.items() if v[0] == 'pass')
lost = P(cr) - P(cn); print("lost without reading at the checkpoint", sum(lost.values()), "; still lost now", sum((P(r) - P(n)).values()), "; of the checkpoint's passes, not passing now without reading", sum((P(cr) - P(n)).values()))
print("passed at the checkpoint with reading, not now with reading:", dict(P(cr) - P(r)))
for k, v in sorted(n.items()):
    if v[0] != 'pass': print("  ", k[0], k[1], v[1], v[0], "| with reading", r.get(k, ('?',))[0], "| checkpoint read", cr.get(k, ('?',))[0])
