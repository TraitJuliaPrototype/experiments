# formed.py <base dir> <fix dir> <reading>: how many answers were formed, unhandled or raised on each build, and those lost
import sys,glob
def load(d):
    r={}
    for f in glob.glob(d+"/*.tsv"):
        for l in open(f,errors="replace"):
            p=l.rstrip("\n").split("\t")
            if len(p)==5 and p[3]==sys.argv[3]: r[(p[0],p[1])]=p[4]
    return r
a,b=load(sys.argv[1]),load(sys.argv[2])
n=0
import collections; c=collections.Counter()
for k in b:
    if k in a:
        u=lambda s: "raised" if s.startswith("RAISED") else "unhandled" if "unhandled" in s else "answer"
        c[(u(a[k]),u(b[k]))]+=1
        if u(a[k])=="answer" and u(b[k])=="unhandled": print(k[1][:300],"\n   ",a[k][:300])
print(c)
