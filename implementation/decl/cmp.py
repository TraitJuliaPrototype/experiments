# the cases whose answer differs between two logs of twins.sh.   cmp.py <base.tsv> <new.tsv>
import sys
def rd(p):
    d={}
    for l in open(p):
        c=l.rstrip('\n').split('\t')
        if len(c)>4: d[c[0],c[1]]=(c[3],' '.join(c[4:])[:int(sys.argv[3]) if len(sys.argv)>3 else 230])
    return d
a,b=rd(sys.argv[1]),rd(sys.argv[2])
for k in sorted(set(a)|set(b)):
    x,y=a.get(k,('-','')),b.get(k,('-',''))
    if x[0]!=y[0]: print(k[0],k[1],'|',x[0],'->',y[0],'|',y[1] if y[0]!='ok' else x[1])
