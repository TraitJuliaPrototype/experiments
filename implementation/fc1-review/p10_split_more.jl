# fc1-review p10 (E-613, the addendum): F3's fix (julia fc1 9f91f7c2b1) on shapes beyond p2: is there a shape where the
# build asserts or refuses a branch's result and the record does not flag that class at the statement?
#   SemiNoinl: semi-concrete, the method `@noinline` (the inliner invokes the instance: asserted, not disjoint)
#   SemiUnion: semi-concrete, the result a union disjoint from Int (`String` or `Symbol`)
#   SemiWithin: semi-concrete, the result within Int where the byte is constant (the instance wider)
#   SemiMulti: semi-concrete, two returns, String and Int (wider, not disjoint)
#   TwoMembers: two members by use in one split, one semi-concrete disjoint, one only wider
#   PropNoinl: constant propagation, the method `@noinline` (invoked: the instance's result)
#   Thrower: the member's method only throws
#     julia --project=<TraitWorld> p10_split_more.jl
using TraitWorld
const CC = Base.Compiler
println("# p10: julia ", Base.GIT_VERSION_INFO.commit_short)
const G = Ref(0)
module SemiNoinl
struct S <: IO; x::Int; end
@noinline Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end
module SemiUnion
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? (s.x > 0 ? "one" : :one) : s.x
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end
module SemiWithin
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? s.x : "two"
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end
module SemiMulti
struct S <: IO; x::Int; end
function Base.write(s::S, b::UInt8)
    b == 0x01 || return 0
    s.x > 0 && return "pos"
    return s.x
end
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end
module TwoMembers
struct S <: IO; x::Int; end
struct T <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x
Base.write(t::T, b::UInt8) = Base.inferencebarrier(t.x)
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : length(args) > 1 ? S(1) : T(2)); write(h.io, 0x01) % Int)
end
module PropNoinl
struct S <: IO; x::Int; end
@noinline Base.write(s::S, b::UInt8) = (Main.G[] += 1; b == 0x01 ? "one" : s.x)
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end
module Thrower
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = error("no")
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end

inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
function checked(mainf)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    errors, _ = CC.closed_check(Any[inst(mainf, Vector{String})], world, nothing; keep)
    named = Set{Any}()
    for (warn, e) in errors
        site = e isa CC.TrimVerifier.DeclaredWider ? e.site : e isa CC.TrimVerifier.CallMissing ? e : nothing
        site === nothing && continue
        disj = site isa CC.TrimVerifier.CallMissing && (st = site.codeinfo.code[site.stmtidx]; Meta.isexpr(st, :invoke) &&
               CC.TrimVerifier.verify_is_declared_disjoint(st.args[1]))
        cls = e isa CC.TrimVerifier.DeclaredWider ? :asserted : disj ? :disjoint : nothing
        cls === nothing && continue
        fmi = nothing; fpc = 0
        for (def, pc) in CC.TrimVerifier.shadow_written_frames(site.codeinfo.debuginfo, site.stmtidx)
            m = CC.TrimVerifier.shadow_frame_mi(def)
            m === nothing || (fmi = m; fpc = pc)
        end
        push!(named, (fmi, fpc, cls))
    end
    flagged = Set{Any}()
    work = Any[]; seen = IdSet{Any}()
    for ci in keep.codes
        r = CC.call_record(ci); r === nothing || push!(work, r)
    end
    while !isempty(work)
        r = pop!(work); r in seen && continue; push!(seen, r)
        for row in r.rows
            row.flags & CC.CRF_ASSERTED != 0 && push!(flagged, (r.mi, Int(row.pc), :asserted))
            row.flags & CC.CRF_DISJOINT != 0 && push!(flagged, (r.mi, Int(row.pc), :disjoint))
            row.frames === nothing || append!(work, row.frames)
        end
    end
    CC.closed_drop!(keep, world)
    return named, flagged
end
callw(io) = write(io, 0x01)
function kinds(S)
    ir, rt = only(Base.code_ircode_by_type(Tuple{typeof(callw), S}; optimize_until = "CC: CONVERT"))
    ks = String[]
    for i in 1:length(ir.stmts)
        info = ir.stmts[i][:info]
        info isa CC.ConstCallInfo && append!(ks, [string(nameof(typeof(r))) for r in info.results])
        info isa CC.MethodMatchInfo && push!(ks, "instance")
    end
    return string(join(ks, ","), " -> ", rt)
end
str(xs) = sort!([string(x[1].def.name, "@", x[2], " ", x[3]) for x in xs])
nmiss = 0
for M in (SemiNoinl, SemiUnion, SemiWithin, SemiMulti, TwoMembers, PropNoinl, Thrower)
    named, flagged = try checked(M.main) catch err; println(M, ": check failed: ", first(sprint(showerror, err), 300)); continue end
    missing = setdiff(named, flagged)
    global nmiss += length(missing)
    ks = join([string(nameof(S), ": ", try kinds(S) catch; "?" end) for S in (getglobal(M, :S), (isdefined(M, :T) ? (getglobal(M, :T),) : ())...)], "; ")
    println(nameof(M), " (", ks, "): the build names ", str(named), " | the record flags ", str(flagged), " | named, not flagged: ", str(missing))
end
println("p10: named and not flagged in all: ", nmiss)
println("p10: done")
