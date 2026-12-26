# project: TraitWorld
# Gate (W-192 FT-S3; traits §10.5, §13, §14.3; the design note, rule 26): the fully typed surface `TraitBase`, the option
# `surface`.
# - `TraitBase` exports Base's functions with declared signatures, Base's and BaseTraits' traits and their operations, each
#   the same object as in Base (or BaseTraits); it defines no method; `TraitBase.LinearAlgebra` the same for LinearAlgebra;
# - a module restricted to the surface whose generic functions over `Iterable`, `Indexable` and `Equatable` stay in it
#   defines in `@enforce_fully_typed`;
# - a module that uses `Base.accumulate`, `count`, interpolation and dot syntax is named at each use, at its line; refused
#   (`SurfaceError`) in `@enforce_fully_typed`, warned otherwise.
#     julia --project=<TraitWorld> n101_trait_base_surface.jl
using TraitWorld, Test
import LinearAlgebra
const TW = TraitWorld
const TB = TraitWorld.TraitBase
inner(e) = (while e isa LoadError; e = e.error; end; e)

# 1. the surface's names
exported = IdSet{Any}(getglobal(TB, n) for n in names(TB) if isdefined(TB, n))
for n in names(TB)
    v = getglobal(TB, n)
    (v isa Module || n === :TraitBase) && continue
    # (a name the surface takes from Base is Base's object; BaseTraits' own names, `HasLength` the alias among them, are
    # not Base's `HasLength`, the value of `IteratorSize`, traits §10.1)
    Base.binding_module(TB, n) === Base && @test getglobal(Base, n) === v
end
for f in (show, print, println, repr, hash, isequal, ==, isless, iterate, getindex, setindex!, length, firstindex, push!,
          Base.Equatable, Base.BoolLike, Iterable, Indexable, MutableIndexable, HasLength, IntegerLike,
          convert, Base.IteratorSize, Base.IteratorEltype, IndexStyle, Reiterable, ConvertsTo,   # (the first tier, FT-T1)
          Base.Floatable, string, copy, isempty, haskey, get, ncodeunits, similar, sum)   # (what Base states of a part of a function, stage decl)
    @test f in exported
end
for f in (accumulate, count, map)
    @test !(f in exported)
end
nown = Ref(0)
Base.visit(Core.methodtable) do m
    m isa Method && (m.module === TB || m.module === TB.LinearAlgebra) && !(m.name in (:eval, :include)) && (nown[] += 1)
end
@test nown[] == 0
@test TB.LinearAlgebra.ldiv! === LinearAlgebra.ldiv!
@test TB.LinearAlgebra.Solvable === TW.Solvable
println("TraitBase: ", length(names(TB)), " names; declared functions: ", join(TB.DECLARED, " "))

# 2. a module that stays in the surface, and the check that stops at the surface
include_string(Main, raw"""
module SurfOK
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export countof, firstpos, describe
function countof(xs::Iterable{T}, y::T)::Int where {T <: Base.Equatable}
    n = 0
    for x in xs
        if x == y
            n += 1
        end
    end
    return n
end
function firstpos(xs::Indexable{T}, y::T)::Int where {T <: Base.Equatable}
    i = firstindex(xs)
    stop = i + length(xs) - 1
    while i <= stop
        xs[i] == y && return i
        i += 1
    end
    return 0
end
describe(x::Int)::String = repr(x)
end
""")
@test isempty(surface_uses(SurfOK, TB))
@test SurfOK.countof([1, 2, 1], 1) == 2
@test SurfOK.firstpos(["a", "b"], "b") == 2
@test SurfOK.describe(3) == "3"

@test isfullytyped(check_fully_typed(SurfOK))

# 3. a module that leaves the surface: each use named at its line
src_bad(mode) = """
module SurfBad_$mode
using TraitWorld
@$(mode) @trait_module surface = TraitBase
export twice, describe2, total
function twice(v::Vector{Int})::Vector{Int}
    w = Base.accumulate(+, v)
    w .= 2 .* v
    return w
end
describe2(x::Int)::String = "x = \$x"
total(v::Vector{Bool})::Int = count(v)
end
"""
logs = Test.collect_test_logs() do
    include_string(Main, src_bad("warn_not_fully_typed"))
end[1]
@test any(l -> occursin("`Base.accumulate` is not in the fully typed surface", string(l.message)), logs)
uses = surface_uses(Main.SurfBad_warn_not_fully_typed, TB)
foreach(u -> println("  ", u), uses)
names_ = [u.name for u in uses]
@test "Base.accumulate" in names_
@test "count" in names_
@test !any(u -> u.kind === :syntax && occursin("interpolation", u.form), uses)      # (`string` of any value is stated)
@test any(u -> u.kind === :syntax && occursin("broadcast", u.form), uses)
@test all(u -> u.line > 0, uses)
@test !any(u -> occursin("convert", u.name), uses)          # the declared result's conversion is the declaration's syntax
err = try include_string(Main, src_bad("enforce_fully_typed")); nothing catch e; inner(e) end
@test err isa SurfaceError
@test occursin("`Base.accumulate` is not in the fully typed surface", sprint(showerror, err))
println("surface forms of SurfBad: ", surface_forms(Main.SurfBad_warn_not_fully_typed, TB))

println("n101_trait_base_surface: OK")
