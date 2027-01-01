"""E-1028: the tables from the rows of walk.jl.   python3 -I table.py <rows dir>
A method is a source line (package, file, line): keyword wrappers and the like are counted once with their method.
`at a union`: option or union. The other classes are counted apart (C as written does not refuse them)."""
import sys, os, glob, collections, random
def read(p):
    for line in open(p):
        new, pkg, mod, name, file, ln, binds, sig = line.rstrip('\n').split('\t')
        yield new, pkg, (pkg, file, int(ln)), name, [b.split('\x1f') for b in binds.split('\x1e')], sig
def group(pkg):
    return 'Base+stdlib' if pkg in STD else 'packages'
STD = set("Base Core Compiler Dates Printf Random LinearAlgebra Logging Unicode UUIDs TOML SHA Serialization Sockets Mmap Libdl Artifacts Pkg REPL Markdown InteractiveUtils LibGit2 Downloads SparseArrays FileWatching Distributed Base64 Tar ArgTools NetworkOptions LibCURL Profile SuiteSparse Test Future SharedArrays StyledStrings JuliaSyntaxHighlighting LazyArtifacts".split())
def count(rows):
    m = collections.defaultdict(set); i = collections.Counter()
    for new, pkg, key, name, binds, sig in rows:
        ks = {b[1] for b in binds}
        m['all'].add(key); i['all'] += 1
        for k in ('option', 'union', 'Any', 'abstract', 'unionall'):
            if k in ks: m[k].add(key); i[k] += 1
        u = [b for b in binds if b[1] in ('option', 'union')]
        if u:
            m['atunion'].add(key); i['atunion'] += 1
            if all(int(b[3]) == 0 for b in u): m['typeonly'].add(key); i['typeonly'] += 1
    return m, i
COLS = ('all', 'atunion', 'option', 'union', 'typeonly', 'Any', 'abstract', 'unionall')
def show(title, rows):
    m, i = count(rows)
    print(f"| {title} | " + " | ".join(f"{len(m[c])} / {i[c]}" for c in COLS) + " |")
def head():
    print("| | " + " | ".join(COLS) + " |"); print("|" + "---|" * (len(COLS) + 1))
files = sorted(glob.glob(os.path.join(sys.argv[1], '*.tsv')))
data = {os.path.basename(f)[:-4]: list(read(f)) for f in files}
print("Cells: methods / instances. `work`: made by the workload; `load`: present after the `using` lines.\n")
for which in ('work', 'load'):
    print(f"## {which}\n"); head()
    for tag, rows in data.items():
        for g in ('Base+stdlib', 'packages'):
            show(f"{tag}, {g}", [r for r in rows if r[0] == which and group(r[1]) == g])
    print()
print("## by package: methods at a union / methods with a named variable (work, nocache)\n")
for tag, rows in data.items():
    if not tag.startswith('nocache'): continue
    a = collections.defaultdict(set); u = collections.defaultdict(set)
    for new, pkg, key, name, binds, sig in rows:
        if new != 'work': continue
        a[pkg].add(key)
        if any(b[1] in ('option', 'union') for b in binds): u[pkg].add(key)
    print(f"- {tag}: " + ", ".join(f"{p} {len(u[p])}/{len(a[p])}" for p in sorted(u, key=lambda p: -len(u[p]))))
