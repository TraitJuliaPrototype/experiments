# Gate (compiler §10.4; finding 369): code that a member's failed check ends on another task while an inference holds it.
#  1. Each site by itself, no threads: a cached callee's answer is taken and the frame stays in its world; the constant
#     interpreter does not interpret the code; the code made to stand for a constant's call is ended with a callee it names,
#     so that its caller is; and an instance not filled yet, whose worlds are empty too, still stops inference.
#  2. Three tasks compile functions at the member a block uses for the first time at the same moment, for 15 s in a child
#     process with four threads: every use raises the member's `ImplementError`, no block raises another error.
# On julia a842dc7181 1 fails at three of the four, and in 2 some blocks raise a `TypeError` (E-748).
#     julia --project=<TraitWorld> n157_ended_edge.jl
# project: TraitWorld
const CC = Core.Compiler
@noinline n157_c0(x) = x + 1
n157_c1(x) = x + 1    # (its source is kept, which the constant interpreter needs)
n157_f0(x) = n157_c0(x) * 2
mi_of(f) = CC.specialize_method(which(f, Tuple{Int}), Tuple{typeof(f), Int}, Core.svec())
ci_of(f) = (precompile(f, (Int,)); mi_of(f).cache)
ended(ci) = ci.max_world < ci.min_world
end_it(ci) = ccall(:jl_invalidate_code_instance, Cvoid, (Any, UInt), ci, ci.min_world - 1)
sh(e) = "raised " * first(sprint(showerror, e), 60)
bad = String[]
rule(name, want, f) = (r = try f() catch e; sh(e) end; println("  ", name, ": ", r); startswith(r, want) || push!(bad, name * ": " * r))
let c = ci_of(n157_c0), d = ci_of(n157_c1), interp = CC.NativeInterpreter(Base.get_world_counter()), w = CC.get_inference_world(interp)
    frame() = CC.InferenceState(CC.InferenceResult(mi_of(n157_f0)), :no, interp)
    irsv() = CC.IRInterpretationState(interp, d, d.def, Any[CC.Const(n157_c1), CC.Const(1)], w)
    irsv() === nothing && error("n157_ended_edge: the constant interpreter takes no code here: the gate tests nothing")
    end_it(c); end_it(d)
    ended(c) && ended(d) || error("n157_ended_edge: the code is not ended: the gate tests nothing")
    rule("cached answer", "taken", () -> (sv = frame(); CC.return_cached_result(interp, which(n157_c0, Tuple{Int}), c, sv, false, false); "taken"))
    rule("constant interpreter", "none", () -> irsv() === nothing ? "none" : "interpreted")
    rule("a constant's call", "ended", () -> (sv = frame(); push!(sv.edges, c); ended(CC.codeinst_as_edge(interp, sv, nothing)) ? "ended" : "not ended, its callee is"))
    u = ccall(:jl_new_codeinst_uninit, Any, (Any, Any), mi_of(n157_c0), nothing)
    rule("not filled", "raised", () -> (sv = frame(); applicable(CC.update_valid_age!, sv, u) ? CC.update_valid_age!(sv, u) : CC.update_valid_age!(sv, CC.world_range(u)); "taken"))
end
const PROG = normpath(joinpath(@__DIR__, "..", "w352-review", "prog"))
const PROJ = dirname(Base.active_project())
const CHILD = """
using TraitWorld
module RP; using TraitWorld; include(raw"$(joinpath(PROG, "pkgs", "RP", "src", "defs.jl"))"); end
using .RP: run1, nspf, nspg
const stop = Threads.Atomic{Bool}(false); const cur = Threads.Atomic{Int}(0)
for _ in 1:3
    Threads.@spawn begin
        last = 0
        while !stop[]; k = cur[]; if k > last; last = k; run1(nspf, Val(k)); else GC.safepoint(); yield(); end; end
    end
end
function main()
    n = 0; wrong = String[]; t0 = time()
    while time() - t0 < 15
        n += 1; Threads.atomic_xchg!(cur, n)
        r = try Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val(\$n)), run1(nspg, 3)); end)) catch e; (string(typeof(e)), "") end
        startswith(r[1], "raised Impl") && r[2] == "2" || push!(wrong, string(n, ": ", r))
    end
    println("RESULT ", n, " blocks, wrong ", length(wrong), "; first ", first(wrong, 3))
end
main(); stop[] = true
"""
o = read(ignorestatus(pipeline(`timeout -k 5 120 $(Base.julia_cmd()) --startup-file=no -t 4,0 --project=$PROJ -e $CHILD`; stderr = devnull)), String)
m = match(r"RESULT (\d+) blocks, wrong (\d+).*", o)
println("  ", m === nothing ? "no result: " * first(o, 300) : m.match)
m === nothing ? push!(bad, "tasks: no result") : parse(Int, m[1]) < 50 ? error("n157_ended_edge: only $(m[1]) blocks: the gate tests nothing") :
    parse(Int, m[2]) == 0 || push!(bad, "tasks: $(m[2]) of $(m[1]) blocks wrong")
isempty(bad) || error("n157_ended_edge: " * join(bad, "; "))
println("n157_ended_edge: OK")
