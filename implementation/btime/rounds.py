# rounds.py: `perf script` of a build on stdin -> the output's inference by round: a round ends where the compiler's closed_build_reinfer!,
# closed_invalidate_callers! run; for each, seconds and what it holds
import sys,re
from collections import Counter
S=[];cur=None
for line in sys.stdin:
    if not line.strip():
        if cur: S.append(cur)
        cur=None; continue
    if line[0] not in ' \t' or cur is None:
        m=re.search(r'\s(\d+)\s+(\d+\.\d+):',line); cur=(float(m[2]),m[1],[]); continue
    p=line.split(None,1); cur[2].append(p[1] if len(p)>1 else '')
if cur: S.append(cur)
def has(st,*k): return any(any(x in f for x in k) for f in st)
main=Counter(x for _,x,_ in S).most_common(1)[0][0]
M=[(t,st) for t,x,st in S if x==main and has(st,'compile_and_emit_native')]
t0=M[0][0]; cut=[]
for t,st in M:
    if has(st,'closed_build_reinfer','closed_invalidate_callers'):
        if not cut or t-cut[-1][1]>0.3: cut.append([t,t])
        cut[-1][1]=t
b=[t0]+[c[1] for c in cut]+[M[-1][0]]
K=[('hints for __init__',('compile_hint',)),('verifier',('verify_typeinf_trim',)),('used types, members (closed_note_used!, candidates)',('closed_note_used','closed_candidates','closed_task','closed_no_member','closed_note_unlisted')),('reinfer: invalidation',('closed_build_reinfer','closed_invalidate')),('garbage collection',('gc_collect','gc_mark','gc_sweep')),('code of the process compiled',('jl_compile_method_internal','_jl_compile')),('optimize',('_optimize_','julia_optimize','run_passes')),('inference',('typeinf',))]
for i in range(len(b)-1):
    C=Counter(); 
    for t,st in M:
        if b[i]<t<=b[i+1] or (i==0 and t==b[0]): C[next((n for n,k in K if has(st,*k)),'other')]+=1
    print(f"round {i+1}: {b[i+1]-b[i]:5.2f} s  "+", ".join(f"{n} {c/499:.2f}" for n,c in C.most_common(8)))
