# owners.py <dump.tsv> <nm> [<other dump.tsv>] : the output's instances by owner. The owner is the most downstream root among the method's and
# its types': Main (the program), then the packages, the library, Base (with Core and the standard libraries). The machine code's bytes come
# from the object's symbols, matched to the instances in order and by name. Per owner: instances, inference time (s, with the optimizer),
# statements, bytes; of the code that is not the program's: the share whose code names the program, and, with the second dump (a build of the
# package's own entries, without the program), the share that build compiles too (the same instance, its code of the same length).
import sys,re,difflib
from collections import defaultdict
rows=[l.rstrip('\n').split('\t') for l in open(sys.argv[1])]
norm=lambda s: re.sub(r'[^A-Za-z0-9]','',s)
def demangle(s):
    s=re.sub(r'^(julia_|japi1_)','',s); s=re.sub(r'_\d+(_gfthunk)?$','',s)
    return norm(re.sub(r'(YY|NOT|AND|OR|PERCENT|HASH|QMARK|MINUS|PLUS|STAR|SLASH|LT|GT|EQ)\.','',s))
syms=[]
for l in open(sys.argv[2]):
    p=l.split()
    if len(p)==4 and re.match(r'(julia|japi1)_',p[3]) and not p[3].endswith('_gfthunk') and '__gnu' not in p[3]: syms.append((demangle(p[3]),int(p[1],16)))
wrap=[int(l.split()[1],16) for l in open(sys.argv[2]) if re.search(r' (jfptr|jlplt|jlcapi|j)_',l)]
names=[norm(r[1]) for r in rows]; size=[0]*len(rows)
sm=difflib.SequenceMatcher(None,names,[s for s,_ in syms],autojunk=False); hit=0
for tag,i1,i2,j1,j2 in sm.get_opcodes():
    if tag=='equal' or (tag=='replace' and i2-i1==j2-j1):
        for a,b in zip(range(i1,i2),range(j1,j2)): size[a]=syms[b][1]; hit+=syms[b][1]
total=sum(b for _,b in syms)
print(f"# {len(rows)} instances, {len(syms)} functions of theirs in the object, {total} bytes, {100*hit/total:.1f} % matched; wrappers {sum(wrap)} bytes")
def owner(r):
    s=set(r[3].split(','))
    if 'Main' in s: return 'program'
    s-={'Core','Base'}
    if not s: return 'Base'
    pk=s-{'TraitWorld'}
    std={'Libdl','Dates','Statistics','Random','LinearAlgebra','Printf','Unicode','Markdown','Logging','UUIDs','Sockets','FileWatching','Artifacts','TOML','SHA','InteractiveUtils','StyledStrings','Compiler','Pkg','REPL','Mmap','Serialization','Distributed'}
    if pk-std: return 'packages'
    return 'library' if 'TraitWorld' in s else 'Base'
other=None
if len(sys.argv)>3: other={r[8]:r[6] for r in (l.rstrip('\n').split('\t') for l in open(sys.argv[3]))}
A=defaultdict(lambda:[0,0.0,0,0]); N=defaultdict(lambda:[0,0.0,0,0]); K=defaultdict(lambda:[0,0.0,0,0])
for r,b in zip(rows,size):
    o=owner(r); v=(1,float(r[5]),int(r[6]),b)
    for d,c in ((A,True),(N,r[4]=='true'),(K,other is not None and other.get(r[8])==r[6])):
        if c:
            for k in range(4): d[o][k]+=v[k]
T=[sum(A[o][k] for o in A) for k in range(4)]
f=lambda v: f"{v[0]:6} inst {100*v[0]/T[0]:5.1f} % | {v[1]:7.2f} s {100*v[1]/T[1]:5.1f} % | {v[2]:7} stmts {100*v[2]/T[2]:5.1f} % | {v[3]:8} bytes {100*v[3]/max(1,T[3]):5.1f} %"
for o in ('program','packages','library','Base'):
    if o in A: print(f"{o:9} {f(A[o])}")
print(f"{'all':9} {f(T)}")
R=lambda D:[sum(D[o][k] for o in D if o!='program') for k in range(4)]
print(f"{'reusable by its types':34} {f(R(A))}")
print(f"{'  of it, its code names the program':34} {f(R(N))}")
if other is not None: print(f"{'  of it, in the package-only build':34} {f(R(K))}")
