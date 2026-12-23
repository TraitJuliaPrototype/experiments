# owners.py <dump.tsv> [n] : an image's bytes by kind, and by what holds them: each object's bytes go to its chain of first queuers (a tree); for each
# child of a root the bytes under it, and the heaviest subtrees whose own node is a named thing (a method, a type's name, a module, a binding).
import sys,collections
sys.setrecursionlimit(10**6)
P=[];Z=[];T=[];N=[]
for l in open(sys.argv[1],errors='replace'):
    f=l.rstrip('\n').split('\t')
    if len(f)<5: continue
    P.append(int(f[1]));Z.append(int(f[2]));T.append(f[3]);N.append(f[4])
k=int(sys.argv[2]) if len(sys.argv)>2 else 30; n=len(P); tot=sum(Z)
print(f"{n} objects, {tot/1e6:.2f} MB")
c=collections.Counter(); m=collections.Counter()
for t,z in zip(T,Z): c[t]+=z; m[t]+=1
print("by type (MB, objects):"); [print(f"  {z/1e6:7.2f} {m[t]:8d} {t[:90]}") for t,z in c.most_common(k)]
kids=[[] for _ in range(n)]; roots=collections.defaultdict(list)
for i,p in enumerate(P): (kids[p] if p>=0 else roots[p]).append(i)
S=Z[:]; order=[]; st=[i for r in roots.values() for i in r]
while st: i=st.pop(); order.append(i); st.extend(kids[i])
for i in reversed(order):
    if P[i]>=0: S[P[i]]+=S[i]
lab={-1:"the runtime's own roots",-2:"the globals of the compiled code",-3:"the compiled instances",-4:"after",-9:"?"}
for r,v in sorted(roots.items(),reverse=True): print(f"root {lab.get(r,r)}: {sum(S[i] for i in v)/1e6:.2f} MB, {len(v)} children")
name=lambda i: f"{T[i][:40]} {N[i][:110]}"
for r,v in sorted(roots.items(),reverse=True):
    print("== under",lab.get(r,r)); [print(f"  {S[i]/1e6:7.2f} {name(i)}") for i in sorted(v,key=lambda i:-S[i])[:12]]
print("the heavy paths (a node, its heaviest child, … while over 5% of the whole):")
def walk(i,d):
    if S[i]<0.05*tot or d>60: return
    print("  "+" "*min(d,40)+f"{S[i]/1e6:.2f} {name(i)}")
    for j in sorted(kids[i],key=lambda j:-S[j])[:4]: walk(j,d+1)
for r,v in roots.items():
    for i in sorted(v,key=lambda i:-S[i])[:4]: walk(i,0)
