# project: TraitWorld
# Gate (W-192 FT-T1; traits §10.1, §10.4, §10.5, §10.6): the surface's first tier.
# - Base declares no method of `convert` at a kept form, so a conversion at a value known by a set stays static, and a
#   box of `ConvertsTo` is refused where it is made (T-198);
# - Base declares `convert`'s identity, `convert(::Type{T}, x::T)::T`, and `IteratorSize`, `IteratorEltype`, `IndexStyle`
#   at a type with their small unions; `ConvertsTo{T}` is Base's open set, its target an input, its operation `convert`;
# - `TraitBase` holds them, `Reiterable` and `iterstate`, and the values of the trait functions; `surface = TraitBase`
#   binds its names in the module;
# - a module restricted to the surface reads and writes fields of its own types, converts at its declared results and
#   iterates a stream (`Iterable`, one pass) and a collection twice (`Reiterable`), in `@enforce_fully_typed`, with no use
#   outside the surface; its package check enters no frame of Julia's `getproperty`, `setproperty!` or `convert`;
# - a type of Julia's with its own `getproperty` (LinearAlgebra's `LU`) is a use of that method: the package check lists
#   its frame (`surface_calls`);
# - a stream is no `Reiterable`: a method at `Reiterable` takes no `Channel`.
#     julia --project=<TraitWorld> n103_surface_first_tier.jl
using TraitWorld, Test
import LinearAlgebra
const TW = TraitWorld
const TB = TraitWorld.TraitBase
decls(f) = [e[1] => e[2] for e in TW._entries(f)]

# 1. Base's declarations
@test any(p -> p[1] == (Tuple{typeof(convert), Type{T}, T} where {T}), decls(convert))
@test any(p -> p[2] == Union{Base.HasLength, Base.HasShape, Base.IsInfinite, Base.SizeUnknown}, decls(Base.IteratorSize))
@test any(p -> p[2] == Union{Base.HasEltype, Base.EltypeUnknown}, decls(Base.IteratorEltype))
@test any(p -> p[2] == Union{IndexLinear, IndexCartesian}, decls(IndexStyle))
@test ccall(:jl_is_open_set, Cint, (Any,), Base.ConvertsTo) != 0
@test Int8 <: ConvertsTo{Int} && Int8 <: ConvertsTo{Float64} && !(Int <: ConvertsTo{Float64})
# (`ConvertsTo{T}` has no kept forms, T-198: Base has no method of `convert` at a kept form, so a conversion at a value
# known by any set is the identity's method, compiled statically, as ODECore's interpolant field is; the finding of FT-T1)
@trait Shp103 begin
    ar103(s::Shp103)::Float64
end
struct Cir103; r::Float64; end
@implement Shp103 Cir103 begin
    ar103(c) = c.r
end
cv103(x::Shp103) = convert(Union{Nothing, Shp103}, x)
code103 = code_typed(cv103, (Shp103,))[1].first.code
@test !any(st -> Meta.isexpr(st, :call) && st.args[1] == GlobalRef(Main, :convert), code103)
@test !any(m -> m.module === Base && occursin("Dynamic", string(m.sig)), methods(convert))
# T-198's expected failure: no box of `ConvertsTo{T}` exists (traits §10.6 says one converts the value it holds); the
# box is refused where it is made, naming the deviation (open issue 282's interim). A gate flips it where T-198 is retired
@test_throws ArgumentError Dynamic{ConvertsTo{Float64}}(Int8(3))
@test occursin("T-198", try Dynamic{ConvertsTo{Float64}}(Int8(3)); "" catch e; sprint(showerror, e) end)

# 2. the surface's names
ex = IdSet{Any}(getglobal(TB, n) for n in names(TB) if isdefined(TB, n))
for f in (convert, Base.IteratorSize, Base.IteratorEltype, IndexStyle, IndexLinear, IndexCartesian, Reiterable, iterstate, ConvertsTo)
    @test f in ex
end
@test TB.IteratorTraits.HasLength === Base.HasLength && TB.IteratorTraits.SizeUnknown === Base.SizeUnknown

# 3. a module restricted to the surface
include_string(Main, raw"""
module Tier1
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export Acc, add!, total, twopass
mutable struct Acc
    n::Int
    s::Float64
end
function add!(a::Acc, x::Float64)::Acc
    a.n = a.n + 1
    a.s = a.s + x
    return a
end
total(a::Acc)::Float64 = a.s
function twopass(xs::Reiterable{Float64})::Float64
    s = 0.0
    for x in xs
        s = s + x
    end
    m = 0.0
    for x in xs
        m = m + x * x
    end
    return m - s
end
function drain(xs::Iterable{Int})::Int
    n = 0
    for x in xs
        n = n + x
    end
    return n
end
end
""")
@test isempty(TW.surface_uses(Tier1))
# the option binds the surface's names in the module (`using TraitBase`): one TraitWorld does not export
@test Base.invokelatest(getglobal, Tier1, :IteratorTraits) === TB.IteratorTraits
calls = TW.surface_calls(Tier1)
for (m, tt) in calls
    println("  surface call: ", m.name, " -> ", tt)
end
callee(tt) = (u = Base.unwrap_unionall(tt); u isa DataType ? u.parameters[1] : nothing)
@test !any(c -> callee(c[2]) in (typeof(getproperty), typeof(setproperty!), typeof(convert)), calls)
@test Tier1.twopass([1.0, 2.0]) == 2.0 && Tier1.drain((c = Channel{Int}(2); put!(c, 1); put!(c, 2); close(c); c)) == 3
@test_throws MethodError Tier1.twopass(Channel{Float64}(1))

# 4. a type of Julia's with its own `getproperty` is a use of that method
include_string(Main, raw"""
module Tier1LU
using TraitWorld
import LinearAlgebra
@warn_not_fully_typed @trait_module surface = TraitBase
export lower11
lower11(F::LinearAlgebra.LU{Float64, Matrix{Float64}, Vector{Int}})::Float64 = F.L[1, 1]
end
""")
calls = TW.surface_calls(Tier1LU)
# (`surface_calls` is the present check's record: the bounds engine writes none)
@test (isdefined(TW, :Bounds) && TW.Bounds.use_bounds()) ? isempty(calls) : any(c -> callee(c[2]) === typeof(getproperty), calls)
println("n103_surface_first_tier: OK")
