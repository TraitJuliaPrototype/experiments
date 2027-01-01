# under.py <mark> [n] [HZ]: `perf script` on stdin; the functions under the outermost frame that holds <mark>, inclusive and self seconds
import sys,re
from collections import Counter
mark=sys.argv[1]; N=int(sys.argv[2]) if len(sys.argv)>2 else 60; HZ=float(sys.argv[3]) if len(sys.argv)>3 else 499
S=[];cur=None
for line in sys.stdin:
    if not line.strip():
        if cur: S.append(cur)
        cur=None; continue
    if line[0] not in ' \t' or cur is None: cur=[]; continue
    p=line.split(None,1); f=p[1].strip() if len(p)>1 else ''; f=re.sub(r'\s*\([^()]*\)$','',f); f=re.sub(r'^(julia_|jfptr_|japi1_|ijl_)','',f); f=re.sub(r'(_\d+)+$','',f); cur.append(f)
if cur: S.append(cur)
inc=Counter(); se=Counter(); n=0
for st in S:
    k=[i for i,f in enumerate(st) if mark in f]
    if not k: continue
    n+=1; st=st[:k[-1]]
    for f in set(st): inc[f]+=1
    if st: se[st[0]]+=1
print(f"{n/HZ:.2f} s under {mark}"); print('-- inclusive'); [print(f"{c/HZ:6.2f} {f}") for f,c in inc.most_common(N)]
print('-- self'); [print(f"{c/HZ:6.2f} {f}") for f,c in se.most_common(N//2)]
