# E-548: the dispatch samples of a profile (<out>.folded), by the innermost C function and by the C
# function just below the dispatch entry. Usage: python3 dispatch_split.py logs/C3.folded
import sys, collections, gzip
ENTRY = {"jl_apply_generic","ijl_apply_generic","apply_generic_reach","jl_apply_generic_plain","jl_apply_generic_facts",
         "jl_apply_generic_reach","ijl_apply_generic_reach","ijl_invoke","jl_invoke","_jl_invoke","jl_f__apply_iterate","jl_f_invoke",
         "jl_lookup_generic_","ijl_invokelatest"}
def isjulia(f): return "." in f and "::" not in f and not f.startswith("_")
leaf = collections.Counter(); below = collections.Counter(); n = 0
for line in (gzip.open(sys.argv[1], "rt") if sys.argv[1].endswith(".gz") else open(sys.argv[1])):
    st, c = line.rsplit(" ", 1); c = int(c); fr = st.split(";")
    # walk from the leaf outward through C frames
    cs = []
    for f in reversed(fr):
        if isjulia(f): break
        cs.append(f)
    if not any(f in ENTRY for f in cs): continue
    if any(f.startswith(("gc_","jl_gc_","ijl_gc_")) or "llvm" in f.lower() or f.startswith(("jl_emit","emit_")) for f in cs): continue
    n += c
    leaf[cs[0]] += c
    # the outermost entry, and the frame inside it
    idx = max(i for i, f in enumerate(cs) if f in ENTRY)
    chain = " > ".join(reversed(cs[:idx+1][-3:]))
    below[chain] += c
print("dispatch samples:", n)
print("\n-- innermost C function")
for k, v in leaf.most_common(20): print(f"{v:7d} {100*v/n:5.1f} %  {k}")
print("\n-- the entry and the frames below it (outermost first, up to 3)")
for k, v in below.most_common(20): print(f"{v:7d} {100*v/n:5.1f} %  {k}")
