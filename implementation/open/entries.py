# entries.py <before> <after>: the two folders of passes.sh: the entries that pass on one alone, with the faults (an entry read at several signatures passes where each does)
import sys,glob,os
def rows(d):
    r={}
    for f in sorted(glob.glob(d+'/*.log')):
        cur=None
        for l in open(f):
            a=l.rstrip('\n').split('\t')
            if a[0]=='V': cur=(a[1],a[2],a[4],a[7] if len(a)>7 else ''); e=r.setdefault(cur,[True,[]]); e[0]&=a[3]=='pass'
            elif a[0]=='F' and cur: r[cur][1].append('   '.join(a[2:]))
    return r
b,n=rows(sys.argv[1]),rows(sys.argv[2])
print('entries',len(b),len(n),'; pass',sum(v[0] for v in b.values()),sum(v[0] for v in n.values()))
for t,x,y in (('LOST',b,n),('GAINED',n,b)):
    k=[q for q in x if x[q][0] and not y.get(q,[False])[0]]
    print(t,len(k))
    for m in sorted({q[0] for q in k if q not in y}): print('  ',m,': not read,',sum(q[0]==m and q not in y for q in k))
    for q in k:
        if q in y: print('  ',*q); [print('       ',f) for f in y[q][1]]
