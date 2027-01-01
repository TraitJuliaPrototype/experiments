# uphases.py: `perf script` of a process on stdin -> by phase of `using`, then inclusive and self time by function.
# A sample goes to the first phase whose mark its stack holds, asked from the innermost kind of work outwards.
import sys, re
from collections import Counter
S=[]; cur=None
for line in sys.stdin:
    if not line.strip():
        if cur: S.append(cur)
        cur=None; continue
    if line[0] not in ' \t' or cur is None:
        m=re.search(r'\s(\d+)\s+(\d+\.\d+):',line); cur=(float(m[2]) if m else 0.0,m[1] if m else '',[]); continue
    p=line.split(None,1); f=p[1].strip() if len(p)>1 else ''
    cur[2].append(f)
if cur: S.append(cur)
def nm(f):
    f=re.sub(r'\s*\(([^()]*)\)$',lambda m:'' if 'nknown' not in f else ' ('+m[1].split('/')[-1]+')',f); f=re.sub(r'_\d+$','',f); return f
PH=[('read an image: edges checked (insert_backedges)',('insert_backedges','verify_method')),
    ('read an image: ambiguities at a load',('_ambiguities_at_load','_ambiguities_load_hook')),
    ("library: the load's checks (_image_methods_hook, callbacks)",('_image_methods_hook','run_package_callbacks')),
    ('compile: inference',('typeinf',)),
    ('garbage collection',('gc_collect','_jl_gc_collect','gc_mark','gc_sweep')),
    ('compile: LLVM and code generation',('libLLVM','jl_emit_','emit_function','jl_compile_codeinst','_jl_compile')),
    ('read an image: methods activated, dispatch',('jl_activate_methods','jl_insert_method','jl_method_table_activate','jl_method_table_insert')),
    ('read an image: memberships replayed',('membership',)),
    ('read an image: types made unique, data copied',('jl_restore','jl_read_','ijl_restore')),
    ('read an image: the files opened',('dlopen','_dl_','jl_load_dynamic','jl_dlopen')),
    ('__init__ of a package',('init_restored_module','run_module_init','jl_init_restored','jl_module_run_init')),
    ('which file: the cache files checked',('stale_cachefile','compilecache','locate_package','find_all_in_cache')),
    ('loading.jl, other',('require','julia__include','__require')),
    ]
ts=[t for t,_,_ in S]; n=len(S); T=max(ts)-min(ts); 
tid=Counter(x for _,x,_ in S); print(f"# {n} samples over {T:.2f} s; by thread {tid.most_common(4)}")
# the period: samples are at a fixed rate of CPU time
per=T/n if len(tid)==1 else None
import os
w=1/float(os.environ.get('HZ','2999'))
C=Counter()
for _,_,st in S:
    for p,k in PH:
        if any(any(x in f for x in k) for f in st): C[p]+=1; break
    else: C['not in a load: start, exit, the script']+=1
for p,c in C.most_common(): print(f"{c*w:7.3f} s {100*c/n:5.1f} %  {p}")
inc=Counter(); se=Counter()
for _,_,st in S:
    g=[nm(f) for f in st]
    if g: se[g[0]]+=1
    for f in set(g): inc[f]+=1
print("-- inclusive"); [print(f"{c*w:7.3f} s  {f}") for f,c in inc.most_common(int(os.environ.get('NI','90')))]
print("-- self"); [print(f"{c*w:7.3f} s  {f}") for f,c in se.most_common(40)]
