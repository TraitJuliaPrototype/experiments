# Review of open issue 294's rule (f294), probe p2: what `fully_typed` tells a user about a session where a lookup that
# does not cover its call has matches at abstract signatures whose callees the session does not inline. Julia's
# inliner makes no case of such a match in a session (`compileable_specialization`: an abstract signature is not
# compileable), so the call stays a dynamic call. RT12b's shape (n110) with `Integer` and `AbstractFloat` methods.
#     julia --project=TraitWorld p2.jl
using TraitWorld
const CC = Base.Compiler

module RA
using TraitWorld
@trait_module
const R = Ref(0)
@noinline g(x::Integer) = (R[] += 1; 1.0)
@noinline g(x::AbstractFloat) = (R[] += 2; 2.0)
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

# the same with concrete methods (n110's RT12b, not inlined)
module RC
using TraitWorld
@trait_module
const R = Ref(0)
@noinline g(x::Int) = (R[] += 1; 1.0)
@noinline g(x::Float64) = (R[] += 2; 2.0)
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

# a covering lookup at one abstract match, not inlined (the record's rule 4; the same gap before the rule)
module RV
using TraitWorld
@trait_module
const R = Ref(0)
@noinline g(x::Integer) = (R[] += 1; 1.0)
function main(args::Vector{String})
    v = Integer[1, 2, Int8(3)]
    s = 0.0
    for x in v
        s += g(x)
    end
    return s
end
end

val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
for M in (RA, RC, RV)
    @assert M.main(String[]) == 3.0
    r = fully_typed(M.main, (Vector{String},))
    println("== ", M)
    println("isfullytyped(r) = ", isfullytyped(r), "; isfullytyped(r; session = true) = ", isfullytyped(r; session = true))
    println("session sites: ", [s.call for s in r.session_sites])
    # the session's code of main, at its policy
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(M.main), Vector{String}}, 1, Base.get_world_counter())))
    ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt)); ci = ci.next; end
    facts = CC.ci_policy_facts(ci)
    e = CC.decode_effects(ci.ipo_purity_bits)
    println("main's code: policy facts ", facts, ", nortsite ", CC.is_nortsite(e), ", nodyncall ", CC.is_nodyncall(e))
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(M.main), Vector{String}}; optimize = true, interp))
    for (i, st) in enumerate(src.code)
        s = sprint(show, st)
        (occursin("isa", s) || occursin(".g", s) || occursin("throw_methoderror", s)) && println("    ", i, "  ", s)
    end
    rec, how = CC.call_record_on_demand(mi, Base.get_world_counter(), facts)
    println("record (", how, "):")
    for x in rec.rows
        x.flags & CC.CRF_NESTED == 0 || continue
        hit = x.callee === M.g || any(t -> (m = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t; m isa Core.MethodInstance && m.def isa Method && m.def.name === :g && m.def.module === M), x.targets)
        hit && println("    pc ", x.pc, " kind ", x.kind, " (fact 1, dynamic 9) flags ", string(x.flags, base = 16), " targets ", x.targets)
    end
end
