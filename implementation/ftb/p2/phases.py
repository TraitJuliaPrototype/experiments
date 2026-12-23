# phases.py: `perf script` of a build on stdin -> seconds by phase. Each sample goes to the first phase whose mark its stack holds; a sample with
# no mark (LLVM keeps no frame pointers, so its stacks are cut) goes to the phase the process was in: before the output's compile, inside its
# inference, in code generation, or in the output's LLVM. The scale: samples / their number * the process's sampled time (its first to last sample).
import sys, re
from collections import Counter
S=[]; cur=None
for line in sys.stdin:
    if not line.strip():
        if cur: S.append(cur)
        cur=None; continue
    if line[0] not in ' \t' or cur is None:
        m=re.search(r'(\d+\.\d+):',line); cur=(float(m[1]) if m else 0.0,[]); continue
    p=line.split(None,1); cur[1].append(p[1].strip() if len(p)>1 else '')
if cur: S.append(cur)
def has(st,*k): return any(any(x in f for x in k) for f in st)
first=lambda *k: next((t for t,st in S if has(st,*k)),None)
last=lambda *k: next((t for t,st in reversed(S) if has(st,*k)),None)
tout=first('jl_write_compiler_output'); tce=first('compile_and_emit_native'); tce1=last('compile_and_emit_native'); tdump=first('jl_dump_native')
C=Counter()
for t,st in S:
    llvm=bool(st) and 'libLLVM' in st[0]
    if has(st,'gc_collect','gc_mark','gc_sweep'): p='garbage collection'
    elif tout is None or t<tout: p='before the output: LLVM, code for the process' if llvm else 'before the output: start, packages, program, script'
    elif has(st,'jl_dump_native') or (tdump and t>=tdump): p='LLVM: optimize and write the machine code' if llvm else 'around LLVM: write the files'
    elif has(st,'verify_typeinf_trim'): p='verifier'
    elif has(st,'compile_and_emit_native') or (tce and tce<=t<=tce1):
        if has(st,'jl_compile_method_internal','jl_compile_codeinst','_jl_compile') or llvm: p='in inference: code for the process'
        elif has(st,'_optimize_','julia_optimize','run_passes','ipo_dataflow'): p='optimization (Julia)'
        else: p='inference'
    elif has(st,'jl_emit_native','emit_function','jl_emit_code','jl_create_native','aot_link_output') or llvm: p='code generation (to LLVM)'
    else: p="write the image's data"
    C[p]+=1
T=S[-1][0]-S[0][0]; n=len(S)
print(f"# {n} samples over {T:.1f} s")
for p,c in sorted(C.items(),key=lambda x:-x[1]): print(f"{c/n*T:6.2f} s  {100*c/n:5.1f} %  {p}")
