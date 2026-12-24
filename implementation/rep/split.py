#!/usr/bin/env python3
# split.py <folded>: the samples of a profile by the phase nearest the leaf, split by whether they are under a report (the library's hook)
import sys, collections
def phase(fr):
    # code the runtime infers in order to run it (the outermost such frame under the report): the reporting code's own compile
    if any(f.startswith('_fully_typed_hook@') for f in fr):
        fr=fr[[i for i,f in enumerate(fr) if f.startswith('_fully_typed_hook@')][0]:]
        for f in fr:
            if f.split('@')[0] in ('jl_type_infer','jl_type_infer_policy'): return 'infer code to run (the reporting code itself)'
    for f in reversed(fr):
        n=f.split('@')[0]
        if 'jl_emit' in n or 'addModule' in n or 'jl_compile_codeinst' in n or 'jl_ORC' in n or 'llvm::' in n: return 'codegen'
        if n=='jl_type_infer' or n=='jl_type_infer_policy': return 'infer code to run (the reporting code itself)'
        if n in ('closed_check',): return 'closed_check, other'
        if n=='get_verify_typeinf_trim': return 'closed_check: verify'
        if n in ('ssa_inlining_pass!','run_passes_ipo_safe','optimize') and any(x.startswith('closed_check@') for x in fr): return 'closed_check: optimize'
        if n=='typeinf' and any(x.startswith('closed_check@') for x in fr): return 'closed_check: infer'
        if n.startswith('_record_sites'): return 'record query'
        if n=='_build_base': return 'read the build\'s replacements of Base'
        if n=='_pirate_sites': return 'pirates'
        if n=='showerror': return 'print'
    return 'other'
c=collections.Counter(); tot=0; hook=0; incl=collections.Counter()
for l in open(sys.argv[1]):
    s,n=l.rsplit(' ',1); n=int(n); fr=s.split(';'); tot+=n
    u=any(f.startswith('_fully_typed_hook@') for f in fr); hook+=n*u
    c[('report  ' if u else 'program ')+phase(fr)]+=n
    if u:
        for f in set(fr): incl[f]+=n
print(f'samples {tot}, under a report {hook}')
for k,v in c.most_common(): print(f'{v:7d} {100*v/tot:5.1f} %  {k}')
print('inclusive, under a report:')
for k,v in incl.most_common(90): print(f'{v:7d}  {k}')
