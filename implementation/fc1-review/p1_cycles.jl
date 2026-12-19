# fc1-review p1 (E-613): rule 11 / open issue 296 on shapes the stage's gate does not cover.
# (a) a plain SCC of four members (a ring a3 -> b3 -> c3 -> a3 and an inner ring b3 <-> d3), c3 keeping a covering
#     @noinline call at an abstract signature (rule 4's shape): every member's bit, a fully typed caller of a3 and of d3.
# (b) a mixed cycle, fully typed `fm` <-> plain `QM.gm`, whose only fault is a call on a path that raises in fm (the
#     class "a fault reached only on a path that raises": inference merges it, the record's rule by path does not);
#     `fs` the same body outside a cycle. The record's answer of fm against fs: does the cycle's share bring in the bits
#     of the plain member, which Julia's cycle merge made from fm's own effects?
#     julia --project=<TraitWorld> p1_cycles.jl
using TraitWorld
const CC = Base.Compiler
println("# p1: julia ", Base.GIT_VERSION_INFO.commit_short)
const HAS = isdefined(CC, :record_answer)

module Q3
const R = Ref(0)
@noinline leaf(x::Integer) = (R[] += 1; 1)
function a3(n::Int, v::Vector{Integer}); n <= 0 && return 0; return b3(n - 1, v) + 1; end
function b3(n::Int, v::Vector{Integer}); n <= 0 && return 0; return (isodd(n) ? c3(n - 1, v) : d3(n - 1, v)) + 1; end
function c3(n::Int, v::Vector{Integer}); leaf(v[1]); return a3(n - 1, v); end
function d3(n::Int, v::Vector{Integer}); n <= 0 && return 0; return b3(n - 1, v) + 2; end
end
eval(Base.pushmeta!(:(ft3a(n::Int, v::Vector{Integer}) = Q3.a3(n, v)), :fully_typed_warn))
eval(Base.pushmeta!(:(ft3d(n::Int, v::Vector{Integer}) = Q3.d3(n, v)), :fully_typed_warn))

@noinline hdyn(v::Vector{Any}) = v[1] + 1
module QM
gm(n::Int, v::Vector{Any}) = Main.fm(n, v)
end
eval(Base.pushmeta!(:(fm(n::Int, v::Vector{Any}) = (n < -100 && throw(ArgumentError(string(hdyn(v)))); n <= 0 ? 0 : QM.gm(n - 1, v) + 1)), :fully_typed_warn))
eval(Base.pushmeta!(:(fs(n::Int, v::Vector{Any}) = (n < -100 && throw(ArgumentError(string(hdyn(v)))); n <= 0 ? 0 : 1)), :fully_typed_warn))

const TI = Tuple{Int,Vector{Integer}}
const TA = Tuple{Int,Vector{Any}}
for (f, T) in ((ft3a, TI), (ft3d, TI), (fm, TA), (fs, TA))
    @assert precompile(f, Tuple(T.parameters))
end
precompile(QM.gm, (Int, Vector{Any}))

instance(f, T) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T.parameters...}, 1, Base.get_world_counter()))::Core.MethodMatch)
function codes(f, T)
    out = Core.CodeInstance[]
    mi = instance(f, T)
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
val(a) = a isa GlobalRef ? getglobal(a.mod, a.name) : a isa QuoteNode ? a.value : a
function keeps(f, T, g; facts = false)
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(f), T.parameters...}; optimize = true,
                                          interp = CC.NativeInterpreter(Base.get_world_counter(); facts)))
    any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === g, src.code)
end
has_check(f, T) = begin
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(f), T.parameters...}; optimize = true,
                                          interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)))
    any(st -> Meta.isexpr(st, :foreigncall) && st.args[1] == Expr(:tuple, QuoteNode(:jl_not_fully_typed)), src.code)
end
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
function show_code(name, f, T)
    for ci in codes(f, T)
        rec = CC.call_record(ci)
        s = string(name, ": policy facts ", CC.ci_policy_facts(ci), " | ", bits(ci))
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

println("## (a) a plain SCC of four, c3 keeping leaf(v[1])")
println("c3 keeps leaf: ", keeps(Q3.c3, TI, Q3.leaf), "; a3 keeps leaf: ", keeps(Q3.a3, TI, Q3.leaf),
        "; b3: ", keeps(Q3.b3, TI, Q3.leaf), "; d3: ", keeps(Q3.d3, TI, Q3.leaf))
for (n, f) in (("a3", Q3.a3), ("b3", Q3.b3), ("c3", Q3.c3), ("d3", Q3.d3)); show_code(n, f, TI); end
show_code("ft3a", ft3a, TI); show_code("ft3d", ft3d, TI)
println("ft3a has the check: ", has_check(ft3a, TI), "; ft3d has the check: ", has_check(ft3d, TI))

println("## (b) a mixed cycle fm <-> QM.gm; fs the same body outside a cycle")
show_code("fm", fm, TA); show_code("gm", QM.gm, TA); show_code("fs", fs, TA)
println("fm keeps hdyn on a returning path: (optimized code) ", keeps(fm, TA, hdyn; facts = true))
for (n, f) in (("fm", fm), ("fs", fs))
    r = fully_typed(f, (Int, Vector{Any}))
    println(n, ": isfullytyped(session = true) ", isfullytyped(r; session = true), "; session sites ",
            [s.call for s in r.session_sites])
end
println("p1: done")
