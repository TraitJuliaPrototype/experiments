# project: TraitWorld
# Gate (W-192 FT-S3; traits §10.5, §13, §14.3; the design note, rule 26): the fully typed surface `TraitBase`, the option
# `surface`, and the package check that stops at a declaration.
# - `TraitBase` exports Base's functions with declared signatures, Base's and BaseTraits' traits and their operations, each
#   the same object as in Base (or BaseTraits); it defines no method; `TraitBase.LinearAlgebra` the same for LinearAlgebra;
# - a module restricted to the surface whose generic functions over `Iterable`, `Indexable` and `Equatable` stay in it
#   defines in `@enforce_fully_typed`, and its package check stops at its declared calls (`repr` at `Int`: no instance of
#   Base's printing in the closed check, against the control `_MODULAR[] = false`);
# - a module that uses `Base.similar`, `sum`, interpolation and dot syntax is named at each use, at its line; refused
#   (`SurfaceError`) in `@enforce_fully_typed`, warned otherwise;
# - a fully typed package whose check passed is marked, and a later package's check stops at its entries' declarations
#   (no instance of its code), and carries its residuals up.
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
          Base.Floatable, string, copy, isempty, haskey, get, ncodeunits)   # (what Base states of a part of a function, stage decl)
    @test f in exported
end
for f in (similar, sum, map)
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

# the calls the surface did not settle, from the check's own record (proposal 3): `+` at `Int` (an operation's name, no
# declaration settles it there), never `repr` (settled at its declaration)
sc = surface_calls(SurfOK)
println("SurfOK's calls no declaration settled: ", length(sc), ": ", join([string(x[2]) for x in sc], "; "))
# (`surface_calls` is the present check's record: the bounds engine writes none)
@test (isdefined(TraitWorld, :Bounds) && TraitWorld.Bounds.use_bounds()) ? isempty(sc) : any(x -> occursin("typeof(+)", string(x[2])), sc)
calleef(x) = (u = Base.unwrap_unionall(x[2]); u isa DataType && !isempty(u.parameters) ? u.parameters[1] : nothing)
@test !any(x -> calleef(x) in (typeof(repr), typeof(show), typeof(print)), sc)

isbaseprint(mi) = mi.def isa Method && Base.moduleroot(mi.def.module) === Base && mi.def.name in (:repr, :show, :print, :print_to_string, :_show_default)
function probe(M, modular::Bool)
    TW._CODES_PROBE[] = Any[]; empty!(TW._SETTLED_PROBE)
    TW._MODULAR[] = modular
    try
        r = check_fully_typed(M; own = true)
        return r, copy(TW._CODES_PROBE[]::Vector{Any}), copy(TW._SETTLED_PROBE)
    finally
        TW._CODES_PROBE[] = nothing; TW._MODULAR[] = true
    end
end
r1, codes1, settled1 = probe(SurfOK, true)
r0, codes0, _ = probe(SurfOK, false)
println("SurfOK's check: modular ", length(codes1), " instances (", count(isbaseprint, codes1), " of Base's printing), ",
        length(settled1), " calls settled at a declaration; control ", length(codes0), " instances (", count(isbaseprint, codes0), ")")
@test isfullytyped(r1)
@test isfullytyped(r0)
@test count(isbaseprint, codes1) == 0
@test count(isbaseprint, codes0) > 0
@test any(x -> (x[3]::Method).name === :repr, settled1)
@test length(codes1) < length(codes0)

# 3. a module that leaves the surface: each use named at its line
src_bad(mode) = """
module SurfBad_$mode
using TraitWorld
@$(mode) @trait_module surface = TraitBase
export twice, describe2, total
function twice(v::Vector{Int})::Vector{Int}
    w = Base.similar(v)
    w .= 2 .* v
    return w
end
describe2(x::Int)::String = "x = \$x"
total(v::Vector{Float64})::Float64 = sum(v)
end
"""
logs = Test.collect_test_logs() do
    include_string(Main, src_bad("warn_not_fully_typed"))
end[1]
@test any(l -> occursin("`Base.similar` is not in the fully typed surface", string(l.message)), logs)
uses = surface_uses(Main.SurfBad_warn_not_fully_typed, TB)
foreach(u -> println("  ", u), uses)
names_ = [u.name for u in uses]
@test "Base.similar" in names_
@test "sum" in names_
@test !any(u -> u.kind === :syntax && occursin("interpolation", u.form), uses)      # (`string` of any value is stated)
@test any(u -> u.kind === :syntax && occursin("broadcast", u.form), uses)
@test all(u -> u.line > 0, uses)
@test !any(u -> occursin("convert", u.name), uses)          # the declared result's conversion is the declaration's syntax
err = try include_string(Main, src_bad("enforce_fully_typed")); nothing catch e; inner(e) end
@test err isa SurfaceError
@test occursin("`Base.similar` is not in the fully typed surface", sprint(showerror, err))
println("surface forms of SurfBad: ", surface_forms(Main.SurfBad_warn_not_fully_typed, TB))

# 4. a checked package's entries: the check stops at their declarations, and carries their residuals up
# (the present check's alone: the bounds engine marks no module so, and refuses `unsome`, which returns no `T` at a `Some`)
if isdefined(TraitWorld, :Bounds) && TraitWorld.Bounds.use_bounds()
    println("n101_trait_base_surface: OK")
    exit(0)
end
include_string(Main, raw"""
module PkgA101
using TraitWorld
@enforce_fully_typed @trait_module
export scale, unsome
_inner101(x::Float64) = 2.0 * x + 1.0
scale(x::Float64)::Float64 = _inner101(x) - 1.0
function unsome(x::T)::T where {T}
    return something(x)
end
end
module PkgB101
using TraitWorld, ..PkgA101
@enforce_fully_typed @trait_module
export usea, useb
usea(x::Float64)::Float64 = scale(x) + 1.0
useb(x::Int)::Int = unsome(x)
end
""")
# the mark lists the declared functions the check read (the review of FT-S3, V3)
@test isdefined(PkgA101, :__tw_check_passed__)
@test PkgA101.__tw_check_passed__[] isa Vector{Any}
@test typeof(PkgA101.scale).name in PkgA101.__tw_check_passed__[]
@test !(typeof(PkgA101._inner101).name in PkgA101.__tw_check_passed__[])
rb1, cb1, sb1 = probe(PkgB101, true)
rb0, cb0, _ = probe(PkgB101, false)
ina(mi) = mi.def isa Method && mi.def.module === PkgA101
println("PkgB101's check: modular ", count(ina, cb1), " instances of PkgA101's code, control ", count(ina, cb0))
@test count(ina, cb1) == 0
@test count(ina, cb0) > 0
@test any(x -> (x[3]::Method).name === :scale, sb1)
cu = rb1.methods[findfirst(c -> c.method.name === :useb, rb1.methods)]
println("useb rests on: ", cu.rests_on)
@test any(x -> occursin("something", x) && occursin("through", x), cu.rests_on)
println("n101_trait_base_surface: OK")
