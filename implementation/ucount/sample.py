"""E-1028: the methods at a union made by the workloads (all rows files), and a random sample of them.
   python3 -I sample.py <rows dir> pkg          every method of a package (not Base, Core or a standard library)
   python3 -I sample.py <rows dir> std <n> <seed>   n methods of Base and the standard libraries, drawn with the seed
Each with its types bound and the source around its line."""
import sys, os, glob, random, collections
STD = set("Base Core Compiler Dates Printf Random LinearAlgebra Logging Unicode UUIDs TOML SHA Serialization Sockets Mmap Libdl Artifacts Pkg REPL Markdown InteractiveUtils LibGit2 Downloads SparseArrays FileWatching Distributed Base64 Tar ArgTools NetworkOptions LibCURL Profile SuiteSparse Test Future SharedArrays StyledStrings JuliaSyntaxHighlighting LazyArtifacts".split())
found = collections.defaultdict(set); seen = collections.defaultdict(set)
for f in sorted(glob.glob(os.path.join(sys.argv[1], '*.tsv'))):
    tag = os.path.basename(f)[:-4]
    if sys.argv[2] == 'std' and tag.startswith('nowl'): continue   # the sample was drawn before the nowl runs
    for line in open(f):
        new, pkg, mod, name, file, ln, binds, sig = line.rstrip('\n').split('\t')
        if new != 'work': continue
        for b in binds.split('\x1e'):
            v, k, n, nt, t = b.split('\x1f')
            if k in ('option', 'union'):
                key = (pkg, file, int(ln), name)
                found[key].add(f"{v} = {t} [{k}; in sig {n}, outside Type{{}} {nt}]"); seen[key].add(tag.split('-')[1])
keys = sorted(found)
std = [k for k in keys if k[0] in STD]; pk = [k for k in keys if k[0] not in STD]
print(f"# methods at a union made by a workload: {len(std)} of Base and stdlib, {len(pk)} of packages")
pick = pk if sys.argv[2] == 'pkg' else sorted(random.Random(int(sys.argv[4])).sample(std, int(sys.argv[3])))
BASE = '/p/projects/coen/julia-trait-bound/julia-vanilla/base/'
for i, (pkg, file, ln, name) in enumerate(pick):
    p = file if os.path.isabs(file) and os.path.exists(file) else BASE + file.split('/base/')[-1]
    print(f"\n## {i+1}. {pkg}.{name}  {'/'.join(p.split('/')[-3:])}:{ln}  ({','.join(sorted(seen[(pkg,file,ln,name)]))})")
    for s in sorted(found[(pkg, file, ln, name)])[:2]: print("   ", s)
    try:
        src = open(p).read().split('\n')
        # the method's lines: from its line to the first `end` at its indent, at most 7
        first = src[ln-1]; out = [first]
        if not ('=' in first and not first.rstrip().endswith(('=', '(', ','))) :
            ind = len(first) - len(first.lstrip())
            for s in src[ln:ln+7]:
                out.append(s)
                if s.strip() == 'end' and len(s) - len(s.lstrip()) <= ind: break
        print('\n'.join('      ' + s[:150] for s in out))
    except Exception as e:
        print("      (source not found:", e, ")")
