# what the first check of a session compiles: a --trace-compile --trace-compile-timing file, by function; two files: the difference
import re, sys, collections
def rd(f):
    t = collections.Counter(); n = collections.Counter(); ex = {}
    for l in open(f):
        m = re.match(r'#=\s*([\d.]+) ms =# precompile\(Tuple\{(.*)', l)
        if not m: continue
        x = m[2]
        k = re.match(r'(typeof\([^)]*\)|[\w.]*var"[^"]*"|[\w.]+)', x); k = k[0] if k else x[:60]
        if k in ('typeof(Core.kwcall)',): k += ' ' + ' '.join(re.findall(r'typeof\((\w[\w.!]*)\)', x)[1:2])
        if '#' in k: k = re.sub(r'\d+', 'N', k)
        t[k] += float(m[1]); n[k] += 1; ex.setdefault(k, x[:160])
    return t, n, ex
A = rd(sys.argv[1]); print(sys.argv[1], round(sum(A[0].values())/1000, 2), 's', sum(A[1].values()))
if len(sys.argv) > 2:
    B = rd(sys.argv[2]); print(sys.argv[2], round(sum(B[0].values())/1000, 2), 's', sum(B[1].values()))
    ks = sorted(set(A[0]) | set(B[0]), key=lambda k: -abs(B[0][k] - A[0][k]))
    for k in ks[:40]: print(round(B[0][k] - A[0][k]), 'ms', A[1][k], '->', B[1][k], k, '|', B[2].get(k, A[2].get(k))[len(k):][:110])
else:
    for k, v in A[0].most_common(60): print(round(v), 'ms', A[1][k], k, '|', A[2][k][len(k):][:130])
