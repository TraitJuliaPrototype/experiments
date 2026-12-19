# The review of FT-A3 (b): what the session's compiled code of gate n110's program RT12b does at `g(x)`, `x::Any`, whose
# methods take Int and Float64 (T-202's case): a call left to dispatch, or a split of the two methods with Julia's
# MethodError in the rest (the inliner's fallback where every match is a case and the matches do not cover the call,
# `Compiler/src/ssair/inlining.jl`, `!fully_covered`). And the same for a plain function, for comparison; and what
# `fully_typed` reports.
#     julia --project=<TraitWorld> prt12b.jl
using TraitWorld
const CC = Base.Compiler
module RT12b
using TraitWorld
@trait_module
g(x::Int) = x + 1
g(x::Float64) = x + 2.0
function main(args::Vector{String})
    v = Any[1, 2.0, "x"]
    s = 0.0
    for x in v
        x isa String && continue
        s += g(x)
    end
    return s
end
end
module Plain12
g(x::Int) = x + 1
g(x::Float64) = x + 2.0
function main(args::Vector{String})
    v = Any[1, 2.0, "x"]
    s = 0.0
    for x in v
        x isa String && continue
        s += g(x)
    end
    return s
end
end
for M in (RT12b, Plain12)
    @assert M.main(String[]) == 6.0
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(M.main), Vector{String}}, 1, Base.get_world_counter())))
    ci = mi.cache
    while true
        src = ci.inferred
        src isa String && (src = Base._uncompressed_ir(ci, src))
        calls = String[]
        src isa Core.CodeInfo || (src = (; code = Any[]); push!(calls, "(no code kept: $(typeof(ci.inferred)))"))
        for st in src.code
            Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke) || continue
            s = string(st)
            (occursin("g", s) && (occursin(".g", s) || occursin("throw_methoderror", s) || occursin("invoke", s))) || continue
            occursin(r"\bg\b|throw_methoderror", s) && push!(calls, s)
        end
        println(M, ": code instance owner ", ci.owner, " facts ", CC.ci_policy_facts(ci), " effects ", CC.decode_effects(ci.ipo_purity_bits),
                " nortsite ", CC.is_nortsite(CC.decode_effects(ci.ipo_purity_bits)), " nodyncall ", CC.is_nodyncall(CC.decode_effects(ci.ipo_purity_bits)))
        for c in calls; println("    ", c); end
        isdefined(ci, :next) || break
        ci = ci.next
    end
end
r = fully_typed(RT12b.main, (Vector{String},))
println("fully_typed(RT12b.main): isfullytyped ", isfullytyped(r), ", in a session ", isfullytyped(r; session = true), "; session sites: ",
        join([s.call for s in r.session_sites], "; "))
# the optimized code, as inference and the optimizer make it again at the code's own policy (the session keeps no tree)
for (M, facts) in ((RT12b, true), (Plain12, false))
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
    for (src, rt) in Base.code_typed_by_type(Tuple{typeof(M.main), Vector{String}}; optimize = true, interp)
        println(M, " optimized at facts=", facts, ":")
        for (i, st) in enumerate(src.code)
            s = string(st)
            (Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke)) || continue
            occursin(r"\.g\b|throw_methoderror|isa", s) && println("   ", i, "  ", s)
        end
    end
end
