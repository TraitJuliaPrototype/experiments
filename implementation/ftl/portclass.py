# FT-L (E-587): an image's walks at its activation, from a JULIA_MEMBERSHIP_REPLAY_LOG log: per image, the walks whose
# member names the image's own module (a type the image defines) against the others; their replays, time, and replays
# that ended code. The log prints each image's walks, then its "activation" line.
import sys, gzip, re, collections
def rd(p): return gzip.open(p, 'rt', errors='replace') if p.endswith('.gz') else open(p, errors='replace')
walks = []; cur = None; out = []
for line in rd(sys.argv[1]):
    if line.startswith('walk '):
        member = line[5:].split(' in ')[0]
        cur = {'member': member, 'n': 0, 'ns': 0, 'inv': 0, 'kinds': collections.Counter()}
        walks.append(cur)
    elif line.startswith('replay ') and cur is not None:
        f = line.split()
        cur['n'] += 1; cur['kinds'][f[1]] += 1
        cur['ns'] += int(f[9].split('=')[1])
        if f[4] != 'inv=0' or f[5] != 'miss=0': cur['inv'] += 1
    elif line.startswith('activation '):
        img = line.split()[1].rstrip(':')
        out.append((img, line.strip(), walks)); walks = []; cur = None
for img, aline, ws in out:
    if not ws: continue
    own = [w for w in ws if re.match(r'^(Core\.(Dynamic|Compiled)\{)?' + re.escape(img) + r'\b', w['member'])]
    oth = [w for w in ws if w not in own]
    def s(ws): return "%d walks, %d replays, %.1f ms, %d replays ended code" % (len(ws), sum(w['n'] for w in ws), sum(w['ns'] for w in ws)/1e6, sum(w['inv'] for w in ws))
    print(img, "|", aline.split(': ',1)[1])
    print("  member the image's own:", s(own))
    print("  member older          :", s(oth))
    for w in sorted(oth, key=lambda w: -w['ns'])[:4]:
        print("     %.1f ms %d replays inv %d  %s" % (w['ns']/1e6, w['n'], w['inv'], w['member'][:110]))
