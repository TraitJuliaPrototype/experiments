#!/usr/bin/env python3
"""`perf script` on stdin -> CPU seconds by what the process did. where.py [--steps file.tsv] [--top n] [--procs]
Each sample goes to the first class below that its stack fits. LLVM keeps no frame pointers, so its stacks are cut: a sample whose innermost
frame lies in libLLVM is LLVM's, whatever asked for it. Inside the compiler (a frame of inference or optimization on the stack) a second
split says what the innermost frames do: method lookup, subtyping and intersection, allocation, the compiler's own code.
CPU time of all threads, not wall time. Seconds = samples / 499."""
import sys, re, argparse, collections
ap = argparse.ArgumentParser(); ap.add_argument("--steps"); ap.add_argument("--top", type=int, default=0); ap.add_argument("--procs", action="store_true"); o = ap.parse_args()
HZ = 499
GC = ("gc_collect", "gc_mark", "gc_sweep", "jl_gc_collect", "_jl_gc_collect", "gc_try_claim", "sweep_")
LOOK = ("jl_matching_methods", "ml_matches", "jl_typemap", "typemap_", "jl_method_lookup", "sort_mlmatches", "jl_gf_invoke_lookup", "_gf_invoke_lookup", "jl_type_morespecific", "type_morespecific", "jl_mt_assoc")
SUBT = ("subtype", "intersect", "jl_types_equal", "obviously_disjoint", "jl_isa", "forall_exists", "exists_subtype", "typename_reaches", "membership_range", "jl_could_join", "local_forall", "has_free", "jl_has_")
TYPES = ("inst_datatype", "jl_apply_type", "inst_type", "jl_instantiate", "lookup_type", "jl_substitute", "typekey", "jl_cache_type", "jl_inst", "extract_wrapper", "jl_apply_tuple", "jl_wrapper", "jl_type_union", "simple_")
ALLOC = ("jl_gc_alloc", "jl_gc_small", "jl_gc_big", "ijl_gc_small", "malloc", "_int_", "jl_alloc_", "cfree", "jl_gc_pool", "maybe_collect")
MEMB = ("jl_memberships_activated", "jl_activate_memberships", "membership_dispatch_walk", "jl_membership_dispatch", "jl_declare_membership", "membership_", "jl_activation", "activation_", "related_call")
ACT = ("jl_method_table_activate", "jl_activate_methods", "_method_table_invalidate", "invalidate_", "jl_method_table_insert", "jl_method_invalidate")
VALID = ("insert_backedges", "scan_new_code", "verify_call", "verify_method", "scan_new_method", "store_backedges", "verify_absence", "verify_invokesig", "scan_edge_list")
def anyof(st, marks): return any(m in s for s, _ in st for m in marks)
def inner(st, marks, n=12): return any(m in s for s, _ in st[:n] for m in marks)
def cls(st):
    s0, d0 = st[0]
    if anyof(st, GC): return "garbage collection", ""
    if "libLLVM" in d0: return "LLVM and JIT linking", ""
    if anyof(st, ("jl_restore_package_image", "jl_restore_incremental", "jl_restore_system_image", "ijl_restore_package", "jl_init_restored", "_include_from_serialized", "register_restored", "run_module_init", "run_package_callbacks", "jl_init_", "ijl_init", "jl_image_")):
        if anyof(st, MEMB): return "image load", "memberships put in force"
        if anyof(st, VALID): return "image load", "code validated by its edges"
        if anyof(st, ACT): return "image load", "methods put in force"
        if anyof(st, ("run_module_init", "jl_module_run_initializer", "__init__")): return "image load", "the packages' __init__"
        if anyof(st, ("_dl_", "dlopen", "do_lookup")): return "image load", "dynamic linker"
        return "image load", "data restored, relocated"
    comp = anyof(st, ("typeinf", "abstract_call", "abstract_eval", "closed_check", "_optimize_", "ssa_inlining", "sroa_pass", "adce_pass", "compact!", "ipo_dataflow", "abstract_interpret", "const_prop", "finish!", "finishinfer", "verify_typeinf_trim"))
    if comp:
        k = "optimization (Julia)" if anyof(st, ("optimize", "ssa_inlining", "sroa_pass", "adce_pass", "ipo_dataflow", "run_passes", "convert_to_ircode", "slot2reg", "inlining")) and not anyof(st[:1], ()) else "inference"
        if inner(st, LOOK, 25): return k, "method lookup"
        if inner(st, SUBT): return k, "subtyping, intersection"
        if inner(st, TYPES): return k, "types made"
        if inner(st, ALLOC, 4): return k, "allocation"
        return k, "the compiler's own code"
    if "libjulia-codegen" in d0 or anyof(st, ("emit_function", "jl_emit_", "jl_compile_codeinst", "jl_create_native", "jl_dump_native", "_jl_compile")): return "code generation (Julia to LLVM)", ""
    if anyof(st, MEMB): return "memberships (session)", ""
    if anyof(st, ACT) or anyof(st, ("jl_method_def", "jl_method_table_add")): return "methods defined, code ended", ""
    if anyof(st, ("fl_", "jl_expand", "jl_parse", "JuliaSyntax", "JuliaLowering", "julia_parse", "core_parser", "lower")): return "parsing and lowering", ""
    if anyof(st, ("jl_write_compiler_output", "jl_create_system_image", "jl_save_", "jl_serialize", "jl_insert_into_serialization")): return "writing the image", ""
    if any("/TraitWorld/" in d for _, d in st[:15]): return "the library's own code", ""
    if inner(st, LOOK + ("jl_apply_generic", "ijl_apply_generic", "jl_lookup_generic"), 3): return "run-time dispatch", ""
    if any("/compiled/" in d for _, d in st[:15]): return "code of packages' images", ""
    if "sys.so" in d0 or any("sys.so" in d for _, d in st[:4]): return "Julia's image code (Base, REPL)", ""
    if any(x in d0 for x in ("perf-", "[JIT]", "//anon", "[unknown]")): return "code compiled in the process", ""
    if "libjulia" in d0: return "the runtime, other", ""
    return "other libraries, libc", ""
S = []; cur = None
hdr = re.compile(r"^(.*?)\s+(\d+)/(\d+)\s+(\d+\.\d+):")
for l in sys.stdin:
    if not l.strip():
        if cur and cur[2]: S.append(cur)
        cur = None; continue
    if cur is None:
        m = hdr.match(l); cur = (float(m[4]) if m else 0.0, m[2] if m else "?", []); continue
    p = l.strip().split(None, 1); r = p[1] if len(p) > 1 else ""
    m = re.match(r"(.*) \((.*)\)$", r); cur[2].append((m[1], m[2]) if m else (r, ""))
if cur and cur[2]: S.append(cur)
steps = []
if o.steps:
    for l in open(o.steps).read().splitlines()[1:]:
        f = l.split("\t"); steps.append((f[0], float(f[4]), float(f[4]) + float(f[1]), float(f[1])))
def show(title, X):
    c = collections.Counter(); sub = collections.Counter(); n = len(X)
    for t, p, st in X: k, s = cls(st); c[k] += 1; sub[k, s] += 1
    print(f"## {title}: {n/HZ:.2f} s of CPU")
    for k, v in c.most_common():
        print(f"{v/HZ:7.2f} s {100*v/max(n,1):5.1f} %  {k}")
        for (a, s), w in sub.most_common():
            if a == k and s: print(f"        {w/HZ:7.2f} s   {s}")
show("all", S)
if o.procs:
    for p, _ in collections.Counter(x[1] for x in S).most_common(12): show("process " + p, [x for x in S if x[1] == p])
if steps:
    names = ["inference", "optimization (Julia)", "code generation (Julia to LLVM)", "LLVM and JIT linking", "image load", "garbage collection"]
    print("\n| step | wall s | CPU s | " + " | ".join(names) + " | other |"); print("|---|" + "---|" * (len(names) + 3))
    for n, a, b, w in steps:
        X = [x for x in S if a <= x[0] <= b]; c = collections.Counter(cls(x[2])[0] for x in X); k = [c[y] / HZ for y in names]
        print(f"| {n} | {w:.2f} | {len(X)/HZ:.2f} | " + " | ".join(f"{v:.2f}" for v in k) + f" | {len(X)/HZ-sum(k):.2f} |")
if o.top:
    c = collections.Counter((s[0][:90], d.split('/')[-1]) for _, _, st in S for s, d in [(st[0], st[0][1])])
    print(f"\ninnermost frames:"); [print(f"{v/HZ:7.2f} s  {k[0]}  ({k[1]})") for k, v in c.most_common(o.top)]
