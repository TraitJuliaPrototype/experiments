import re,sys,glob,collections,os
pat=[('waits in the compiler (JIT)',r'compile_codeinst_now'),('waits for a member check',r'member_wait|wait_member|jl_member\w*wait|member_checks'),('waits for an inference lease',r'jl_engine_reserve'),('waits for a runtime lock',r'_jl_mutex_wait'),('main spins in yield: Task not runnable',r'julia_enq_work\w*|julia_error_\d+'),('all idle',r'ijl_task_get_next|uv_run')]
D='/p/projects/coen/julia-trait-bound/wt/hang391'
for tag in sys.argv[1:]:
    c=collections.Counter(); ex=collections.defaultdict(list)
    for g in glob.glob(f'{D}/logs/{tag}-*.gdb' if '/' not in tag else tag):
        t=open(g,errors='replace').read(); forced=b'Force throwing' in open(g[:-4],'rb').read()
        th=re.split(r'\nThread \d+ ',t); main=th[-1]
        k=next((n for n,p in pat[:4] if re.search(p,t)),None) or next((n for n,p in pat[4:] if re.search(p,main)),'other')
        c[(k,'forced' if forced else 'not forced')]+=1; ex[(k,forced)].append(os.path.basename(g))
    print(tag); [print('  ',n,k) for k,n in c.most_common()]
    print('   e.g.',{k[0]+str(k[1]):v[:3] for k,v in ex.items() if 'yield' not in k[0]})
