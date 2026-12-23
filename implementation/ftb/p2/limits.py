# limits.py <logs dir> <runs dir> : the upper limits per program, from results.txt (median of the timed runs), *.phases (scaled to that median),
# *.owners and the timed runs' own `phase:` lines. (i) reuse: the output's inference, optimization, code generation and LLVM on reusable code
# (by inference time and by bytes) cost nothing; (ii) no second check: the program's modules' check at each `module ... end`, measured as the
# time to the script's end less that of the program without modules of its own (own<n>), is paid for the one edited module only; (iii) infer
# once: the output infers and optimizes nothing. "all": the three together. F: vanilla's hello0. Seconds; x: the build / the limit.
import sys,re,statistics as st
L,R=sys.argv[1:3]; res={}
for l in open(f"{L}/results.txt"):
    m=re.match(r'(\S+)-timed-(\d) \| exit 0 \| ([\d.]+) s',l)
    if m: res.setdefault(m[1],[]).append(float(m[3]))
T={k:st.median(v) for k,v in res.items()}
def phases(a):
    return {m[2].strip():float(m[1])/100 for m in (re.match(r'\s*[\d.]+ s\s+([\d.]+) %\s+(.*)',l) for l in open(f"{L}/{a}-perf-1.phases")) if m}
def share(a):
    o=open(f"{L}/{a}.owners").read(); l=re.search(r'reusable by its types.*',o)[0]; p=[float(x) for x in re.findall(r'([\d.]+) %',l)]
    k=re.search(r'in the package-only build.*',o); q=[float(x) for x in re.findall(r'([\d.]+) %',k[0])] if k else None
    return p[1]/100,p[3]/100,(q[1]/100,q[3]/100) if q else None
def script(a): return st.median(float(re.search(r'script done ([\d.]+)',open(f"{R}/{a}-timed-{i}.log").read())[1]) for i in (1,2,3))
F=T['julia-vanilla-hello0']; print(f"F = {F:.1f} s")
print("program                 |     T | output: infer+opt, codegen+LLVM | check of its modules | reusable work, of T-F | (i)        | (ii)       | (iii)      | all")
for a in ('julia-vanilla-plain1','julia-vanilla-plain4','julia-vanilla-plain16','ftb-julia2-plain1','ftb-julia2-plain4','ftb-julia2-plain16','ftb-julia2-prog1','ftb-julia2-prog4','ftb-julia2-prog16','ftb-julia2-table','ftb-julia2-ode'):
    if a not in T: continue
    t=T[a]; p=phases(a); inf=t*(p.get('inference',0)+p.get('optimization (Julia)',0)); gen=t*(p.get('code generation (to LLVM)',0)+p.get('LLVM: optimize and write the machine code',0))
    si,sb,pk=share(a); reuse=inf*si+gen*sb; n=re.search(r'prog(\d+)$',a); c=e=0.0
    if n: c=script(a)-script(a.replace('prog','own')); e=c/int(n[1])
    x=[t-reuse,t-(c-e),t-inf,t-inf-gen*sb-(c-e)]
    print(f"{a:23} | {t:5.1f} | {inf:5.1f} {gen:5.1f}"+" "*19+f"| {c:5.1f}"+" "*15+f"| {reuse:5.1f} s, {100*reuse/(t-F):4.0f} %"+" "*6+"| "+" | ".join(f"{y:4.1f} {t/y:4.1f}x" for y in x))
    if pk: print(f"{'':23}   (i) with only what the package-only build compiles too: {t-inf*pk[0]-gen*pk[1]:.1f} s, {t/(t-inf*pk[0]-gen*pk[1]):.1f}x")
