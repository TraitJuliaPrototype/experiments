# fc1-review p9 (E-613): a cycle of one policy (a trait module's code, compiled by facts) with a member in fully typed
# mode (a record) and a plain member (no record in a session). f4's only call left to dispatch is on a path that raises
# (inference merges it into the bits; the record's rule by path does not count it); g4's own code holds no fault, only
# its call of f4. fs4 is f4's body outside a cycle. Rule 11 shares "each member's own answer, its record's or, for a
# member without one, its code's bits after the passes": g4's bits are the cycle's merged bits, f4's own among them.
#     julia --project=<TraitWorld> p9_mixed_cycle.jl
using TraitWorld
const CC = Base.Compiler
println("# p9: julia ", Base.GIT_VERSION_INFO.commit_short)
const HAS = isdefined(CC, :record_answer)
module T9
using TraitWorld
@trait_module
@noinline hdyn(v::Vector{Any}) = (v[1]::Int) + 1
@noinline hcall(f, x) = f(x)
g4(n::Int, v::Vector{Any}) = f4(n, v)
end
Core.eval(T9, Base.pushmeta!(:(f4(n::Int, v::Vector{Any}) = (n < -100 && throw(ArgumentError(string(hcall(v[1], 1)))); n <= 0 ? 0 : g4(n - 1, v) + 1)), :fully_typed_warn))
Core.eval(T9, Base.pushmeta!(:(fs4(n::Int, v::Vector{Any}) = (n < -100 && throw(ArgumentError(string(hcall(v[1], 1)))); n <= 0 ? 0 : 1)), :fully_typed_warn))
const TA = Tuple{Int,Vector{Any}}
@assert precompile(T9.f4, (Int, Vector{Any})); @assert precompile(T9.fs4, (Int, Vector{Any}))
instance(f, T) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T.parameters...}, 1, Base.get_world_counter()))::Core.MethodMatch)
function codes(f, T)
    out = Core.CodeInstance[]; mi = instance(f, T)
    isdefined(mi, :cache) || return out
    ci = mi.cache
    while true
        (ci.owner === nothing && ci.max_world == typemax(UInt)) && push!(out, ci)
        isdefined(ci, :next) || break
        ci = ci.next
    end
    return out
end
bits(ci) = (e = CC.decode_effects(ci.ipo_purity_bits); string("nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e)))
function own_answer(rec)
    a = 0x00
    for row in rec.rows
        row.flags & CC.CRF_NESTED == 0 || continue
        k = row.kind
        returns = row.flags & CC.CRF_RETURNS != 0 && row.flags & CC.CRF_RAISES == 0
        k === CC.CR_RTSITE && (a |= CC.CRB_RTSITE)
        (returns && (k === CC.CR_RTSITE || k === CC.CR_DYNAMIC)) && (a |= CC.CRB_DYNCALL)
        cyc = HAS && row.flags & CC.CRF_CYCLE != 0
        if CC.cr_settled(k) && k !== CC.CR_BUILTIN && k !== CC.CR_CONSTANT && !cyc
            a |= row.below & CC.CRB_RTSITE
            returns && (a |= row.below & CC.CRB_DYNCALL)
        end
    end
    return a
end
for (n, f) in (("f4", T9.f4), ("g4", T9.g4), ("fs4", T9.fs4))
    for ci in codes(f, TA)
        rec = CC.call_record(ci)
        s = string(n, ": policy facts ", CC.ci_policy_facts(ci), " | ", bits(ci))
        if rec !== nothing
            s *= string(" | record: own rows ", own_answer(rec))
            HAS && (s *= string(", cycle ", rec.cycle, ", record_answer ", CC.record_answer(rec)))
            s *= string(" | rows ", [string(r.pc, ":", r.kind, "/", string(r.flags; base = 16), "/", r.below) for r in rec.rows if r.flags & CC.CRF_NESTED == 0])
        else
            s *= " | no record"
        end
        println(s)
    end
end
for (n, f) in (("f4", T9.f4), ("fs4", T9.fs4))
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(f), Int, Vector{Any}}; optimize = true,
                                          interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)))
    println(n, "'s optimized code by facts: ", join([string(i, ": ", st) for (i, st) in enumerate(src.code) if Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke) || Meta.isexpr(st, :foreigncall)], " ; "))
    r = fully_typed(f, (Int, Vector{Any}))
    println(n, ": isfullytyped(session = true) ", isfullytyped(r; session = true), "; session sites ", [s.call for s in r.session_sites])
end
println("p9: done")
