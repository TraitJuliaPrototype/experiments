# C-192 q3 (E-614): the build's check in a session (`closed_check`) of a member by use of `IO` whose `write` has two
# returns where the build inlines it, by each kind of case result inference makes (gate n116's classification):
#   Inst3  the instance's code (the byte not constant): Union{Int64, String}, wider than Int64;
#   Prop3  a constant's frame (the byte 0x02, a side effect: no semi-concrete): the frame keeps `s.x > 0 ? s.x : "neg"`;
#   Semi3  the semi-concrete code (the byte 0x02, foldable): the same two returns;
#   Disj3  the instance's code, both returns outside Int64 ("one", :two): disjoint.
# Each: what the check names (asserted, disjoint), the φs and checks of `main`'s code, and the phi scan of every code the
# check made. Wanted on the fix: Inst3, Prop3, Semi3 asserted; Disj3 disjoint; no φ site.
#     julia --project=<TraitWorld> q3_check_kinds.jl
using TraitWorld
include(joinpath(@__DIR__, "scan", "phiscan.jl"))
const CC = Base.Compiler
println("# q3: julia ", Base.GIT_VERSION_INFO.commit_short)
const G3 = Ref(0)
module Inst3
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, UInt8(length(args))) % Int)
end
module Prop3
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = (Main.G3[] += 1; b == 0x01 ? "one" : s.x > 0 ? s.x : "neg")
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x02) % Int)
end
module Semi3
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x > 0 ? s.x : "neg"
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x02) % Int)
end
module Disj3
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : :two
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, UInt8(length(args))) % Int)
end
showlines(src) = for (i, st) in enumerate(src.code)
    s = string(st)
    (st isa Core.PhiNode || occursin("_declared", s) || occursin("typeassert", s)) &&
        println("    ", i, ": ", first(s, 160), " :: ", src.ssavaluetypes[i])
end
for M in (Inst3, Prop3, Semi3, Disj3)
    mainf = getglobal(M, :main)
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(mainf), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    errors, _ = CC.closed_check(Any[mi], world, nothing; keep)
    named = String[]
    for (warn, e) in errors
        if e isa CC.TrimVerifier.DeclaredWider
            push!(named, "asserted: " * first(replace(e.site.desc, r"\s+" => " "), 140))
        elseif e isa CC.TrimVerifier.CallMissing && CC.TrimVerifier.shadow_is_disjoint(e)
            push!(named, "disjoint: " * first(replace(e.desc, r"\s+" => " "), 140))
        end
    end
    println(nameof(M), ": the check names ", isempty(named) ? "nothing" : join(named, "; "))
    nsites = 0
    for ci in keep.codes
        s = ci.inferred
        s isa Core.CodeInfo || continue
        nsites += length(PhiScan.scan_code(s))
        m = CC.get_ci_mi(ci)
        (m.def isa Method && m.def.name === :main && parentmodule(m.def) === M) || continue
        println("  the check's code of main:"); showlines(s)
    end
    println("  phi sites in the check's codes: ", nsites)
    CC.closed_drop!(keep, world)
end
println("q3: done")
