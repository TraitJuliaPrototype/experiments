# fc1-review p7 (E-613): follow-ups to p1, p2 and p4.
# (a) p1 (b) again with a mixed cycle inference forms (a global function, not a module's property, open issue 293):
#     fully typed `fm2` <-> plain `gm2`, fm2's only fault a call on a path that raises; `fs2` the same body alone.
# (b) p2's case kinds: the kind of result inference makes for the member's write with the constant byte.
# (c) p4: `isfullytyped(::FullyTypedModuleReport)`'s optimized code by facts; whether `Core.:!==` is a builtin.
#     julia --project=<TraitWorld> p7_followups.jl
using TraitWorld
const CC = Base.Compiler
println("# p7: julia ", Base.GIT_VERSION_INFO.commit_short)
const HAS = isdefined(CC, :record_answer)
@noinline hdyn(v::Vector{Any}) = v[1] + 1
gm2(n::Int, v::Vector{Any}) = fm2(n, v)
eval(Base.pushmeta!(:(fm2(n::Int, v::Vector{Any}) = (n < -100 && throw(ArgumentError(string(hdyn(v)))); n <= 0 ? 0 : gm2(n - 1, v) + 1)), :fully_typed_warn))
eval(Base.pushmeta!(:(fs2(n::Int, v::Vector{Any}) = (n < -100 && throw(ArgumentError(string(hdyn(v)))); n <= 0 ? 0 : 1)), :fully_typed_warn))
const TA = Tuple{Int,Vector{Any}}
@assert precompile(fm2, (Int, Vector{Any})); @assert precompile(fs2, (Int, Vector{Any}))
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
println("## (a) the mixed cycle fm2 <-> gm2; fs2 alone")
show_code("fm2", fm2, TA); show_code("gm2", gm2, TA); show_code("fs2", fs2, TA)
src, _ = only(Base.code_typed_by_type(Tuple{typeof(gm2), Int, Vector{Any}}; optimize = true))
println("gm2's optimized code (plain): ", join(string.(src.code), " ; "))
for (n, f) in (("fm2", fm2), ("fs2", fs2))
    r = fully_typed(f, (Int, Vector{Any}))
    println(n, ": isfullytyped(session = true) ", isfullytyped(r; session = true), "; session sites ", [s.call for s in r.session_sites])
end

println("## (b) the case kinds of p2's members")
module PSemi; struct S <: IO; x::Int; end; Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x; end
module PProp; struct S <: IO; x::Int; end; Base.write(s::S, b::UInt8) = (Main.G[] += 1; b == 0x01 ? "one" : s.x); end
const G = Ref(0)
callw(io) = write(io, 0x01)
for (n, S) in (("Semi", PSemi.S), ("Prop", PProp.S))
    ir, rt = only(Base.code_ircode_by_type(Tuple{typeof(callw), S}; optimize_until = "CC: CONVERT"))
    ks = String[]
    for i in 1:length(ir.stmts)
        info = ir.stmts[i][:info]
        info isa CC.ConstCallInfo && append!(ks, [string(nameof(typeof(r)), r isa CC.SemiConcreteResult ? " (the instance's result " * string(r.edge.rettype) * ")" : "") for r in info.results])
    end
    println(n, ": ", join(ks, ", "), "; the call's type ", rt)
end

println("## (c) isfullytyped(::FullyTypedModuleReport) by facts, optimized")
println("Core.:!== isa Core.Builtin: ", Core.:!== isa Core.Builtin, "; parentmodule ", parentmodule(Core.:!==))
src, rt = only(Base.code_typed_by_type(Tuple{typeof(TraitWorld.isfullytyped), TraitWorld.FullyTypedModuleReport}; optimize = true,
                                       interp = CC.NativeInterpreter(Base.get_world_counter(); facts = true)))
for (i, st) in enumerate(src.code); println("  ", i, ": ", st, " :: ", src.ssavaluetypes[i]); end
src, rt = only(Base.code_typed_by_type(Tuple{typeof(TraitWorld.isfullytyped), TraitWorld.FullyTypedModuleReport}; optimize = false,
                                       interp = CC.NativeInterpreter(Base.get_world_counter(); facts = false)))
println("plainly, unoptimized: ", join([string(i, ": ", st, " :: ", src.ssavaluetypes[i]) for (i, st) in enumerate(src.code)], " ; "))
println("p7: done")
