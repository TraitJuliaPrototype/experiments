# Gate (W-192 FT-6, the design's rules 21 and 22; traits §6.5, §10.4; compiler §6.8): Base's declared signatures
# (`base/declared.jl`) hold for Julia's own methods. Base's methods are defined while no definition hook runs, so
# rule 10 never checks them; this gate does. For each function of Base with declared signatures:
# - the entries nest: where two overlap, the narrower one's result lies within the wider one's;
# - each method of Base, Core and the standard libraries that a declared signature takes, inferred where both apply
#   (the definition hook's reading, `TraitWorld._declared_verdicts`), is within the declared result, or only throws,
#   or is listed below with its reason. A method that leaves the list, or a new one outside, fails the gate.
# - the sets: `Bool <: BoolLike`, `Missing <: BoolLike`, `Int <: Equatable`, `String <: Equatable`; not
#   `Missing <: Equatable`, nor `Vector{Int} <: Equatable`. `Equatable`'s members are Base's concrete types and closed
#   families (traits §10.4): `Rational{Int}`, `Complex{Float64}`, `BigFloat`, `SubString{String}` are; no open abstract
#   type is (`Number`, `Real`, `AbstractString`, `AbstractChar`), nor a type of a package declared under one; a box of
#   `Equatable` is, and compares as the value it holds.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n86_base_declared.jl
using Test, TraitWorld
const TW = TraitWorld
for d in sort(readdir(Sys.STDLIB))
    isfile(joinpath(Sys.STDLIB, d, "src", "$d.jl")) || continue
    try
        Core.eval(Main, :(import $(Symbol(d))))
    catch
    end
end

# The methods of Julia's own that a declaration does not hold for, each with its reason: (function, the method's
# signature as `string(m.sig)`, the verdict). Wider: inferred at an abstract signature, right at every concrete one, or
# a result Julia's own method gives (noted). Kept by `n86_base_declared.jl`; a declaration whose list holds a disjoint
# method of Julia's waits for a decision (the plan's §5.4).
const LISTED = include(joinpath(@__DIR__, "n86_base_declared.list"))
# (the bounds engine reads the 30 others that the present check finds `vacuous` as within; three it reads as wider)
if isdefined(TW, :Bounds) && TW.Bounds.use_bounds()
    filter!(k -> k[3] !== :vacuous || occursin("CHOLMOD", k[2]), LISTED)
    union!(LISTED, [("convert", "Tuple{typeof(convert), Type{T}, NTuple{N, Any}} where {N, T<:Tuple}", :wider),
                    ("convert", "Tuple{typeof(convert), Type{Base.AnnotatedChar{C}}, C} where C<:AbstractChar", :wider),
                    ("copy", "Tuple{typeof(copy), AbstractArray}", :wider)])
end
struct NumLike <: Real; x::Float64; end
mutable struct Fresh end

root_of(m::Method) = (r = Base.moduleroot(m.module); r === Core || r === Base.Compiler ? Base : r)
julias(m::Method) = (r = root_of(m); r === Base || startswith(string(m.file), Sys.STDLIB) ||
                     occursin("/share/julia/stdlib/", string(m.file)) || pkgdir(r) === nothing ||
                     startswith(something(pkgdir(r), ""), Sys.STDLIB))

declared = Any[]
for name in names(Base; all = true)
    isdefinedglobal(Base, name) || continue
    f = getglobal(Base, name)
    # a function, or a type called as a constructor with declared signatures (`IteratorSize`, traits §10.6; FT-T1)
    # (a function's type, bound in Base as `#f`, is no constructor: its TypeName holds the function's entries)
    (f isa Function || (f isa Type && !(f <: Function))) || continue
    ds = ccall(:jl_declared_signatures, Any, (Any,), f)
    ds isa Core.SimpleVector || continue
    any(x -> x[1] === f, declared) || push!(declared, (f, ds))
end

@testset "Base's declared signatures" begin
    @test length(declared) >= 15
    @test Bool <: Base.BoolLike && Missing <: Base.BoolLike && Union{Bool, Missing} <: Base.BoolLike
    @test Int <: Base.Equatable && String <: Base.Equatable && Symbol <: Base.Equatable && Char <: Base.Equatable
    @test !(Missing <: Base.Equatable) && !(Vector{Int} <: Base.Equatable) && !(Any <: Base.Equatable)
    @test Rational{Int} <: Base.Equatable && Complex{Float64} <: Base.Equatable && BigFloat <: Base.Equatable &&
          SubString{String} <: Base.Equatable && Complex{Rational{BigInt}} <: Base.Equatable && Nothing <: Base.Equatable
    @test !(Number <: Base.Equatable) && !(Real <: Base.Equatable) && !(AbstractString <: Base.Equatable) &&
          !(AbstractChar <: Base.Equatable) && !(Irrational{:π} <: Base.Equatable)
    @test !(NumLike <: Base.Equatable)                    # a type declared under an open abstract type
    @test Core.Dynamic{Base.Equatable} <: Base.Equatable
    @test Core.Dynamic{Base.Equatable}(1) == Core.Dynamic{Base.Equatable}(1.0) && 1 == Core.Dynamic{Base.Equatable}(1) &&
          !(Core.Dynamic{Base.Equatable}("a") == 1)
    # Base's declared signatures with an untyped argument that no method covers (the review of FT-S2, U2): a declared
    # call at an unbounded variable needs a method at the stand-in, so these take no unbounded variable (traits §14.3)
    partial = Symbol[]
    for (f, ds) in declared, e in ds
        u = Base.unwrap_unionall(e[1])
        u isa DataType || continue
        ps = Any[u.parameters[2:end]...]
        any(p -> p === Any || (Base.isvarargtype(p) && Base.unwrapva(p) === Any), ps) || continue
        any(p -> p isa TypeVar, ps) && continue
        args = Any[p === Any || Base.isvarargtype(p) ? Fresh : p for p in ps]
        hasmethod(f, Tuple{args...}) || (nameof(f) in partial || push!(partial, nameof(f)))
    end
    println("Base's partial declarations (no method at a fresh type): ", sort(partial))
    @test sort(partial) == [:isless, :ndims, :show, :sprint]   # `show`: its `MIME` form (`show(io, ::MIME"image/png", x)`)
    # the entries nest (rule 22): `TraitWorld._check_nesting` raises where two do not
    for (f, ds) in declared, e in ds
        @test (TW._check_nesting(f, e[1], e[2], e[3]); true)
    end
    faults = Any[]
    seen = Set{Tuple{String,String,Symbol}}()
    counts = Dict{Symbol,Int}()
    for (f, ds) in declared, m in methods(f)
        m = m::Method
        julias(m) || continue
        for v in TW._declared_verdicts(m, ds)
            v.entry[3] === :owed && continue                      # (no declaration of Base's: what a package's method owes)
            counts[v.kind] = get(counts, v.kind, 0) + 1
            v.kind === :within && continue
            v.kind === :wider && v.rt === Union{} && continue     # only throws
            key = (string(nameof(f)), replace(string(m.sig), r"var\"#s\d+\"" => "var\"#s\""), v.kind)
            push!(seen, key)
            key in LISTED || push!(faults, (key, v.rt, string(m.module), string(m.file, ":", m.line)))
        end
    end
    println("verdicts of Julia's methods: ", join(["$k $v" for (k, v) in sort!(collect(counts))], ", "))
    for x in faults
        println("NOT LISTED: ", x)
    end
    stale = setdiff(LISTED, seen)
    for x in stale
        println("LISTED, NO LONGER SO: ", x)
    end
    @test isempty(faults)
    @test isempty(stale)
end
# `convert`'s identity at every concrete type (traits §10.6): the methods listed `vacuous` against it return their
# argument where it is already a `T`, a more specific identity method of Julia's taking it or the method returning `x`.
# A value of each family the list names, and of Base's common types
@testset "convert's identity at the vacuous methods' families" begin
    LA = getglobal(Main, :LinearAlgebra)
    SA = getglobal(Main, :SparseArrays)
    A = [1.0 2.0 0.0; 3.0 4.0 5.0; 0.0 6.0 7.0]
    samples = Any[1, 1.5, big(2), 2//3, 'c', "str", SubString("str", 1, 2), trues(3), falses(2, 2), VecElement(1.0),
                  LA.Bidiagonal(A, :U), LA.SymTridiagonal(A + A'), LA.Tridiagonal(A), LA.Diagonal(A),
                  LA.LowerTriangular(A), LA.UpperTriangular(A), LA.UnitLowerTriangular(A), LA.UnitUpperTriangular(A),
                  SA.sparsevec([1, 3], [1.0, 2.0], 4)]
    for x in samples
        @test convert(typeof(x), x) === x
    end
    # (the family's own method may make the value again, and gives the type)
    for x in Any[LA.Symmetric(A), LA.Hermitian(A), SA.CHOLMOD.Sparse(SA.sparse(A)), SA.CHOLMOD.Dense(A), Base.broadcasted(+, [1, 2], 1)]
        @test convert(typeof(x), x) isa typeof(x)
    end
end
# `copy`'s declared result: an `Array` of the same item type and dimensions (another array's copy is what its own `similar` makes: nothing is stated)
@testset "copy keeps the item type and the dimensions" begin
    for x in Any[[1.0 2.0; 3.0 4.0], [1, 2], Any[1, "a"], zeros(2, 0, 3), fill(1)]
        @test copy(x) isa Array{eltype(x), ndims(x)}
    end
    @test all(e -> e[1] <: Tuple{typeof(copy), Array}, ccall(:jl_declared_signatures, Any, (Any,), copy))
end
println("n86_base_declared: OK")
