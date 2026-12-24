import sys
def rd(p):
    d={}
    for l in open(p,errors='replace'):
        f=l.rstrip('\n').split('\t'); d.setdefault(f[0],[]).append(tuple(f[1:]))
    return d
a,b=map(rd,sys.argv[1:3]); n=int(sys.argv[3]) if len(sys.argv)>3 else 10
c=[k for k in a if k in b]; same=[k for k in c if sorted(a[k])==sorted(b[k])]; diff=[k for k in c if sorted(a[k])!=sorted(b[k])]
print(sys.argv[1],sys.argv[2],"common",len(c),"same",len(same),"differ",len(diff),"only a",len(a)-len(c),"only b",len(b)-len(c))
for k in diff[:n]: print("  ",k[:200],a[k],"->",b[k])
