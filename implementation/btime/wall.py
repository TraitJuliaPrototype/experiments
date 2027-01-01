# wall.py: `perf script` of a build on stdin -> the wall time by phase (from the first and last sample of each phase's function on the
# process's main thread), and in each phase what the main thread's samples hold.
import sys, re
from collections import Counter
HZ=499; S=[]; cur=None
for line in sys.stdin:
    if not line.strip():
        if cur: S.append(cur)
        cur=None; continue
    if line[0] not in ' \t' or cur is None:
        m=re.search(r'\s(\d+)\s+(\d+\.\d+):',line); cur=(float(m[2]),m[1],[]); continue
    p=line.split(None,1); cur[2].append(re.sub(r'\s*\([^()]*\)$',lambda m:' [llvm]' if 'libLLVM' in m[0] else '',p[1].strip()) if len(p)>1 else '')
if cur: S.append(cur)
main=Counter(x for _,x,_ in S).most_common(1)[0][0]
t0=min(t for t,_,_ in S); M=[s for s in S if s[1]==main]
def first(*k): return next((t for t,_,st in M if any(any(x in f for x in k) for f in st)),None)
def last(*k): return next((t for t,_,st in reversed(M) if any(any(x in f for x in k) for f in st)),None)
b=[('start, packages, the program and the script',t0),
   ('inference of the output, in rounds, and the verifier',first('compile_and_emit_native','jl_create_native')),
   ('code generation (to LLVM IR)',first('jl_emit_native')),
   ("the image's data",last('jl_emit_native')),
   ('LLVM: optimize, write the machine code',first('jl_dump_native'))]
end=max(t for t,_,_ in S); b=[(n,t) for n,t in b if t]
KINDS=[('garbage collection',('gc_collect','gc_mark','gc_sweep')),('compile: hooks\' and script\'s own code',('jl_compile_method_internal','jl_compile_codeinst','_jl_compile')),
 ('optimization (Julia)',('_optimize_','julia_optimize','run_passes','ipo_dataflow')),('verifier',('verify_typeinf_trim',)),('closed build: sets, members',('julia_closed_',)),
 ('images read',('jl_restore','ijl_restore','insert_backedges')),('definitions: invalidation',('jl_method_table_activate','jl_method_table_insert')),('inference',('typeinf','compile!','compileNOT'))]
for i,(n,t) in enumerate(b):
    e=b[i+1][1] if i+1<len(b) else end
    C=Counter(); k=0
    for s in M:
        if t<=s[0]<e:
            k+=1
            C[next((a for a,m in KINDS if any(any(x in f for x in m) for f in s[2])),'llvm' if s[2] and '[llvm]' in s[2][0] else 'other')]+=1
    print(f"{e-t:6.2f} s  {100*(e-t)/(end-t0):5.1f} %  {n}"); [print(f"        {c/HZ:6.2f} s  {a}") for a,c in C.most_common(8)]
print(f"{end-t0:6.2f} s  in all; {len(S)/HZ:.1f} s of CPU")
