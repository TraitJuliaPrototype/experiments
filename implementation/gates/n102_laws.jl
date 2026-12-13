# project: TraitWorld
# Gate (W-192 FT-T1; traits §10.6, "Laws"): the laws' test over Base's members. Each trait the surface's first tier
# touches has its laws tested over sample values of Base's types (`check_laws`): `Iterable` (each item a `T`, each state an
# `iterstate(Self)` where the member declares one, Base's trait functions at their declared values), `Reiterable` (two passes the same), `HasTLength`
# (`length` counts the items, a finite `IteratorSize`), `Indexable`, `MutableIndexable`, `Resizable`, `Keyed`, and
# `ConvertsTo{T}` (a `T` or a raise, lossless under `isequal` where it returns: `NaN32` widens to `Float64`; the identity) at Base's numbers. The control: a member
# that breaks each law is found (a collection whose second pass differs, a length that miscounts, a lossy conversion).
#     julia --project=<TraitWorld> n102_laws.jl
using TraitWorld, Test

v = [3, 1, 2]
samples = Dict{Any,Vector{Any}}(
    Reiterable => Any[v, [1.0, 2.5], Bool[1, 0, 1], 1:4, Base.OneTo(3), 0.0:0.5:2.0, view([1, 2, 3, 4], 2:3), [1 2; 3 4],
                      Dict("a" => 1, "b" => 2), Set([1, 5]), "héllo", SubString("abcdef", 2, 4), Int[]],
    Iterable => Any[(c = Channel{Int}(3); put!(c, 1); put!(c, 2); close(c); c), eachline(IOBuffer("a\nb\n")),
                    Iterators.Stateful([1, 2, 3])],
    HasTLength => Any[v, 1:4, Dict(1 => 2), Set([1]), [1 2; 3 4]],
    Indexable => Any[v, 1:4, Base.OneTo(3), view([1, 2, 3, 4], 2:3), Bool[1, 0]],
    MutableIndexable => Any[copy(v), Bool[1, 0, 1], view([1, 2, 3, 4], 2:3)],
    Resizable => Any[copy(v), Bool[1, 0]],
    Keyed => Any[Dict("a" => 1, "b" => 2), Dict(1 => :x)])
for (X, xs) in samples
    fs = check_laws(X, xs)
    isempty(fs) || foreach(println, fs)
    @test isempty(fs)
end
# the streams are no `Reiterable` (traits §10.1): one pass is promised
for x in samples[Iterable]
    @test x isa Iterable && !(x isa Reiterable)
end
@test "héllo" isa Reiterable{Char} && [1, 2] isa Reiterable{Int} && [1, 2] isa Indexable{Int}
# `ConvertsTo{T}` at Base's numbers: the members Base declares, each lawful at sample values
convs = Any[(Int, Any[Int8(3), true, Int32(-5), UInt8(200), 7, big(9)]),
            (Int8, Any[Int(3), 300]), (Float64, Any[Int8(3), Int32(-7), UInt16(9), Float32(0.5), NaN32, -0.0f0, true, 1.5]),
            (BigInt, Any[1, UInt128(7)]), (Bool, Any[0, 1, 2])]
for (T, xs) in convs
    fs = check_laws(ConvertsTo{T}, xs)
    isempty(fs) || foreach(println, fs)
    @test isempty(fs)
end
@test !(Int <: ConvertsTo{Float64})           # the conversion rounds: no member
@test !(Float64 <: ConvertsTo{Int}) && !(Float32 <: ConvertsTo{Int8})   # a float to an integer: -0.0 becomes 0, no member
@test !isempty(check_laws(ConvertsTo{Int}, Any[-0.0]))                  # (a sample that is no member)
@test !(Float64 <: ConvertsTo{Float32})
@test Int32 <: ConvertsTo{Float64} && Float16 <: ConvertsTo{Float64}

# the control: a member that breaks each law is found
mutable struct Drift; k::Int; end              # a second pass differs: no `Reiterable`
Base.iterate(d::Drift, s = 0) = (d.k += 1; s < 2 ? (d.k, s + 1) : nothing)
Base.eltype(::Type{Drift}) = Int
TraitWorld.iterstate(::Type{Drift}) = Int
@implement Reiterable Drift
fs = check_laws(Reiterable, Any[Drift(0)])
@test any(f -> occursin("repeats", f.law), fs)
struct Miscount; end                           # `length` miscounts its items
Base.iterate(::Miscount, s = 0) = s < 2 ? (s, s + 1) : nothing
Base.eltype(::Type{Miscount}) = Int
Base.length(::Miscount) = 5
TraitWorld.iterstate(::Type{Miscount}) = Int
@implement Reiterable Miscount
@implement HasTLength{Int} Miscount
fs = check_laws(HasTLength, Any[Miscount()])
@test any(f -> occursin("counts the items", f.law), fs)
struct Lossy; x::Float64; end                  # a lossy conversion, joined by the source's owner
Base.convert(::Type{Int}, l::Lossy) = round(Int, l.x)
Base.convert(::Type{Lossy}, n::Int) = Lossy(n)      # (so that the value converted back shows what was lost)
@implement ConvertsTo{Int} Lossy
fs = check_laws(ConvertsTo{Int}, Any[Lossy(2.5)])
@test any(f -> occursin("lossless", f.law), fs)
@test !isempty(check_laws(Reiterable, Any[1.0]))   # a sample that is no member
println("n102_laws: OK")
