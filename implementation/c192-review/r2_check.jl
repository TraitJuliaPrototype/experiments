# The review of stage c192, probe r2: the build's check in a session (`closed_check`) at shapes q3 did not cover. Each
# program: what the check names (asserted, disjoint), the φs and checks of the check's code of `main`, and the phi
# scan's disjoint and wider sites outside Base (Base's own, `open_flags`, are vanilla's: the stage's q5).
#   Nest2   a nested split: `write(::Outer, ::UInt8)` calls `write(::IO, ::UInt8)` at a field typed `IO` on one path and
#           returns "three" on the other; `write(::Inner, ::UInt8)` returns "one" or 1. Both wider than Int64.
#   Thr2    two returns and a throw: "one", a throw, or an Int.
#   Trt2    a trait's nested operations (the build's check): `outop` returns `inop`'s result (declared Real) or 3.0
#           under ::Float64; `inop` returns 1 or 2.0.
#   NoSig2  a function known only as `Callable` (no signature): the result the join of the branches, nothing to assert.
#     julia --project=<TraitWorld> r2_check.jl
using TraitWorld
include(joinpath(@__DIR__, "..", "c192", "scan", "phiscan.jl"))
const CC = Base.Compiler
println("# r2: julia ", Base.GIT_VERSION_INFO.commit_short)
module Nest2
struct Inner <: IO; end
Base.write(::Inner, b::UInt8) = b == 0x01 ? "one" : 1
struct Outer <: IO; io::IO; end
Base.write(o::Outer, b::UInt8) = b == 0x01 ? write(o.io, b) : "three"
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : Outer(Inner())); write(h.io, UInt8(length(args))) % Int)
end
module Thr2
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : b == 0x02 ? throw(ArgumentError("two")) : s.x
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, UInt8(length(args))) % Int)
end
module Trt2
using TraitWorld
@trait INN2 begin
    inop2(x::INN2, s)::Real
end
struct MIN2 end
inop2(::MIN2, s) = s > 0 ? 1 : 2.0
@implement INN2 MIN2
@trait OUT2 begin
    outop2(x::OUT2, s)::Float64
end
struct MOU2; i::INN2; end
outop2(o::MOU2, s) = s > 1 ? inop2(o.i, s) : 3.0
@implement OUT2 MOU2
main(args::Vector{String}) = (v = OUT2[MOU2(MIN2())]; outop2(v[1], Float64(length(args))) > 0 ? 0 : 1)
end
module NoSig2
main(args::Vector{String}) = (v = Core.Callable[x -> x > 0 ? 1 : 2.0]; v[1](Float64(length(args))) == 1 ? 0 : 1)
end
showlines(src) = for (i, st) in enumerate(src.code)
    s = string(st)
    (st isa Core.PhiNode || occursin("_declared", s) || occursin("typeassert", s) || occursin("_callable_result", s)) &&
        println("    ", i, ": ", first(s, 150), " :: ", src.ssavaluetypes[i])
end
inbase(m) = (M = m.def isa Method ? m.def.module : nothing; M !== nothing && (M === Base || parentmodule(M) === Base))
total = 0
for M in (Nest2, Thr2, Trt2, NoSig2)
    global total
    mainf = getglobal(M, :main)
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(mainf), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    errors, _ = CC.closed_check(Any[mi], world, nothing; keep)
    named = String[]
    for (warn, e) in errors
        if e isa CC.TrimVerifier.DeclaredWider
            push!(named, "asserted: " * first(replace(e.site.desc, r"\s+" => " "), 110))
        elseif e isa CC.TrimVerifier.CallMissing && CC.TrimVerifier.shadow_is_disjoint(e)
            push!(named, "disjoint: " * first(replace(e.desc, r"\s+" => " "), 110))
        else
            push!(named, "other $(typeof(e)): " * first(replace(sprint(show, e), r"\s+" => " "), 110))
        end
    end
    println(nameof(M), ": the check names ", length(named), isempty(named) ? "" : ":")
    foreach(n -> println("    ", n), named)
    shown = false
    nsites = 0
    for ci in keep.codes
        s = ci.inferred
        s isa Core.CodeInfo || continue
        m = CC.get_ci_mi(ci)
        for (i, T, v, vt, cls) in PhiScan.scan_code(s)
            inbase(m) && continue
            nsites += 1
            println("    SITE ", cls, " in ", m, " stmt ", i, ": φ :: ", T, ", value ", first(repr(v), 40), " :: ", vt)
        end
        (!shown && m.def isa Method && m.def.name === :main && parentmodule(m.def) === M) || continue
        shown = true
        println("  the check's code of main:"); showlines(s)
    end
    println("  phi sites outside Base: ", nsites)
    total += nsites
    CC.closed_drop!(keep, world)
end
println("r2: phi sites outside Base ", total)
