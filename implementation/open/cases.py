# cases.py <dir or review/logs/%s-open.log> <dir>: the review's programs whose verdict two arms do not share, and the wrong passes that stay
import re, sys, os
P = "key p1 p2 p3 p4 p5 p6 p7 p8 p9 p10 p11 p12".split()
def read(where, p):
    t = open(where % p if '%s' in where else os.path.join(where, p + '.log')).read(); out = {}
    for b in t.split('\n## ')[1:]:
        n = b.split('\n')[0]; v = re.search(r'^   = (.*)$', b, re.M); c = re.search(r'^   check: (.*)$', b, re.M)
        k, i = n, 2
        while k in out: k = f"{n} ({i})"; i += 1
        out[k] = (v.group(1) if v else 'not loaded', c.group(1) if c else '')
    return out
A, B = sys.argv[1:3]; stay = []; same = 0
for p in P:
    a, b = read(A, p), read(B, p)
    for n in sorted(set(a) | set(b)):
        x, y = a.get(n, ('none', '')), b.get(n, ('none', ''))
        if x[0] == y[0]: same += 1
        else: print(f"{p}: {n}\n    {x[0]} -> {y[0]}\n    {(y if y[1].startswith('refused') else x)[1][:420]}")
        if y[0] == 'WRONG PASS': stay.append(f"{p}: {n}")
print(f"\nthe same verdict: {same}\nwrong passes that stay: {len(stay)}"); print('\n'.join('    ' + s for s in stay))
