# sum.py [-v] <tsv…>: the twins' rows by judgement; -v each row that is not ok, one line
import sys, collections
v = '-v' in sys.argv
for f in [a for a in sys.argv[1:] if a != '-v']:
    k = collections.Counter(); out = []
    for l in open(f):
        c = l.rstrip('\n').split('\t')
        if len(c) > 4:
            k[c[3]] += 1
            if c[3] != 'ok': out.append((c[3], c[0], ' '.join(c[5:])[:210]))
    print(f.split('/')[-1], dict(k))
    if v:
        for o in sorted(out): print('  ', o[0][:14].ljust(14), o[1].ljust(26), o[2])
