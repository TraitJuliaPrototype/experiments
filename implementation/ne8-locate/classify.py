#!/usr/bin/env python3
"""The samples of a check (bounds.jl, `profile_dump`: a line per sample, innermost frame first) by what the check was doing.
  python3 classify.py <file.samples>
Each sample has one part. Walking outward from the innermost frame:
  compile     Julia compiling code to run it (`jl_compile_method_internal*`): the engine's, the compiler's or the library's own
              code that the image lacks; split into inference/optimization and code generation, and by the function whose call
              met the missing code
  julia       Julia's own inference that the engine asks for (`_julia_rt`, `raise_kind`, `const_result`), by who asked
  engine      everything else: the engine's pass, by its innermost function of a named group
"""
import collections, re, sys
L = [l.rstrip("\n").split(";") for l in open(sys.argv[1]) if "check_bounds" in l or "check_at_end" in l]   # (idle threads' samples left out)
JUL = ("_julia_rt", "raise_kind", "const_result")
fn = lambda x: x.split("@")[0].split(".")[-1]
isb = lambda x: "@bounds.jl" in x
GROUPS = [("lookups (lookup, validity)", ("lookup", "#lookup#17", "validity", "findall")), ("the tripwire", ("tripwire!",)),
          ("the verdict's walks (reach_notes)", ("reach_notes",)), ("notes and places (fault!, row!)", ("fault!", "row!", "place", "=="),),
          ("the entry's predicate (holds)", ("holds", "holds_standin", "_holds_type", "_holds_lat", "_holds_value", "holds_val")),
          ("splits_of", ("splits_of", "_splits_of")), ("place_seeds", ("place_seeds",)), ("check signatures", ("check_signature", "_served_check_signature"))]
part, sub, trig, phase, asked = (collections.Counter() for _ in range(5))
for fr in L:
    ic = next((i for i, x in enumerate(fr) if x.startswith("c:jl_compile_method_internal") or x.startswith("c:ijl_compile_method")), None)
    # (Julia's inference on the engine's behalf runs in the compiler's world; a compile inside it is still a compile)
    ij = next((i for i, x in enumerate(fr) if isb(x) and fn(x) in JUL), None)
    if ic is not None:
        part["compile"] += 1
        inner = fr[:ic]
        ph = "codegen" if any(x.startswith("c:jl_compile_codeinst") or "llvm" in x.lower() for x in inner) else \
             "inference and optimization" if any(x.startswith("c:jl_type_infer") for x in inner) else "other"
        phase[ph] += 1
        t = next((x for x in fr[ic:] if not x.startswith("c:")), "?")
        trig[re.sub(r":\d+$", "", t)] += 1
        o = next((fn(x) for x in fr[ic:] if isb(x) and not fn(x).startswith("#")), "none")
        sub["compile, met in bounds." + o] += 1
    elif ij is not None:
        part["julia's inference asked for"] += 1
    else:
        part["the engine's pass"] += 1
        g = next((n for x in fr if x.find(".") >= 0 for n, fs in GROUPS if fn(x) in fs and (isb(x) or "standin" in x or "package" in x)), None)
        sub["engine: " + (g or "inference's own steps and the call rules")] += 1
    if ij is not None and ic is None:
        k = "the raise rule at each split" if any(isb(x) and fn(x) == "split_raise_rule!" for x in fr) else \
            "a declared function's or an obligation's result" if fn(fr[ij]) != "raise_kind" else "the raise classifier"
        asked[k] += 1
n = len(L)
incl = collections.Counter()
for fr in L:
    for x in {fn(x) for x in fr if isb(x)}: incl[x] += 1
# the innermost C work of the samples that are neither compiling nor Julia's inference asked for
below = collections.Counter()
CW = [("subtyping, intersection, a type's construction", ("subtype", "intersect", "forall_exists", "types_equal", "inst_", "apply_type", "lookup_type")),
      ("the method table's lookup (ml_matches)", ("ml_matches", "matching_methods", "typemap")), ("a collection", ("gc_", "gc_collect")),
      ("run-time dispatch", ("jl_lookup_generic", "apply_generic"))]
for fr in L:
    if any(x.startswith("c:jl_compile_method_internal") for x in fr) or any(isb(x) and fn(x) in JUL for x in fr): continue
    cs = []
    for x in fr:
        if not x.startswith("c:"): break
        cs.append(x)
    k = next((n for x in cs for n, ps in CW if any(q in x for q in ps)), "Julia code and the rest")
    if any("jl_lookup_generic" in x for x in cs) and k != "a collection": k = "run-time dispatch"
    below[k] += 1
def show(t, c, k=14):
    print("\n-- " + t)
    for a, v in c.most_common(k): print(f"{v:7d} {100*v/n:5.1f} %  {a}")
print(f"{sys.argv[1].split('/')[-1]}: {n} samples")
show("the parts", part); show("compiling, by phase", phase); show("compiling, by the engine's function that met it", collections.Counter({k: v for k, v in sub.items() if k.startswith("compile")}), 18)
show("compiling, by the Julia frame that made the call", trig, 25); show("Julia's inference asked for, by the asker", asked)
show("the engine's pass", collections.Counter({k: v for k, v in sub.items() if k.startswith("engine")})); show("the engine's pass, by the innermost C work", below); show("inclusive, by the engine's function", incl, 25)
