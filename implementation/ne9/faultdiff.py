# ne9 (E-801): two logs of cores.sh, entry by entry: the verdicts that differ, and per entry the faults in one and not in the other.
#     python3 faultdiff.py <before.log> <after.log> [-v]
import re,sys
from collections import Counter,OrderedDict
def read(f):
    E=OrderedDict(); cur=None
    for l in open(f):
        l=re.sub(r'Opaque_\d+','Opaque_',l.rstrip('\n'))
        m=re.match(r'(\S.*?) +(pass|refused|notyet)  obligations (\d+)',l)
        if m: cur=E.setdefault(m[1],[m[2],Counter(),int(m[3])]); continue
        m=re.match(r'    (\w+): (.*)',l)
        if m and cur: cur[1][(m[1],m[2])]+=1
        elif l and not l.startswith(' '): cur=None
    return E
a,b=read(sys.argv[1]),read(sys.argv[2]); gone,new=Counter(),Counter()
for e in b:
    x,y=a.get(e),b[e]
    if x is None: print("only after:",e); continue
    if x[0]!=y[0]: print(f"{x[0]} -> {y[0]}: {e}")
    d,n=x[1]-y[1],y[1]-x[1]
    for k in d.elements(): gone[k[0]]+=1
    for k in n.elements():
        new[k[0]]+=1
        if '-v' in sys.argv: print("  new in",e[:70],"|",k[0],k[1][:230])
print("gone",dict(gone)); print("new",dict(new))
