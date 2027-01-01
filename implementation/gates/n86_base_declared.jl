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
# The methods are read in eight processes side by side (one takes twenty minutes); `n86_base_declared.jl <k> 8` is one of them, which prints what it read.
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

const OF = 8
if length(ARGS) == 2
    for (k, (m, f, ds)) in enumerate([(m, f, ds) for (f, ds) in declared for m in methods(f) if julias(m)])
        k % OF == parse(Int, ARGS[1]) || continue
        for v in TW._declared_verdicts(m, ds)
            v.entry[3] === :owed && continue                          # (no declaration of Base's: what a package's method owes)
            println(join(("READ", nameof(f), replace(string(m.sig), r"var\"#s\d+\"" => "var\"#s\""), v.kind, v.rt === Union{}, v.rt, m.module, string(m.file, ":", m.line)), '\t'))
        end
        # (Base's code read as a package's own is 20 GB in all)
        Base.gc_live_bytes() > 15 * 10^8 && (TW.Bounds.drop_code!(); GC.gc())
    end
    println("READ ALL")
    exit()
end
const PARTS = [(c = `$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__) $k $OF`; Threads.@spawn read(c, String)) for k in 0:OF-1]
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
        args = Any[(q = Base.unwrapva(p); q === Any ? Fresh : q) for p in ps]
        hasmethod(f, Tuple{args...}) || (nameof(f) in partial || push!(partial, nameof(f)))
    end
    println("Base's partial declarations (no method at a fresh type): ", sort(partial))
    @test sort(partial) == [:delete!, :get, :isless, :ndims, :rand, :show, :sprint]   # `delete!`: a dictionary type with no method of its own has none; `get`: the form that takes a function first; `show`: its `MIME` form (`show(io, ::MIME"image/png", x)`); `rand`: its first argument is a generator
    # the entries nest (rule 22): `TraitWorld._check_nesting` raises where two do not
    for (f, ds) in declared, e in ds
        @test (TW._check_nesting(f, e[1], e[2], e[3]); true)
    end
    faults = Any[]
    seen = Set{Tuple{String,String,Symbol}}()
    counts = Dict{Symbol,Int}()
    for p in PARTS
        ls = split(fetch(p), '\n'; keepempty = false)
        @test last(ls) == "READ ALL"
        for l in ls
            startswith(l, "READ\t") || continue
            _, f, sig, kind, throws, rt, M, place = split(l, '\t')
            counts[Symbol(kind)] = get(counts, Symbol(kind), 0) + 1
            (kind == "within" || kind == "wider" && throws == "true") && continue     # (only throws)
            key = (string(f), string(sig), Symbol(kind))
            push!(seen, key)
            key in LISTED || push!(faults, (key, rt, M, place))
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
    for x in Any[LA.Symmetric(A), LA.Hermitian(A), SA.CHOLMOD.Sparse(SA.sparse(A)), SA.CHOLMOD.Dense(A), Base.broadcasted(+, [1, 2], 1),
                 LinearIndices(A), LinearIndices((2:3,)), CartesianIndices(A), CartesianIndices((1:2:5, 1:3))]
        @test convert(typeof(x), x) isa typeof(x)
    end
end
# `copy`'s declared result: an `Array` of the same item type and dimensions (of a view of one too), a `Dict`, a `Set` (another array's copy is what its own `similar` makes: nothing is stated)
@testset "copy keeps the item type and the dimensions" begin
    for x in Any[[1.0 2.0; 3.0 4.0], [1, 2], Any[1, "a"], zeros(2, 0, 3), fill(1), view([1.0 2.0; 3.0 4.0], :, 1)]
        @test copy(x) isa Array{eltype(x), ndims(x)}
    end
    @test all(e -> e[1] <: Tuple{typeof(copy), Union{Array,Dict,Set,SubArray{<:Any,<:Any,<:Array}}}, ccall(:jl_declared_signatures, Any, (Any,), copy))
end
println("n86_base_declared: OK")
# The rows at Julia's own containers (compiler §1.2; `base/declared.jl`, "Julia's own containers"), at values: a call's result is
# of the row's type there (n399 meets every such row by a call). The methods listed above as wider or vacuous are read at an abstract signature; these are the same rows at concrete ones.
@testset "the rows at Julia's own containers, at values" begin
    F64, D0, O = Float64, Dict{Symbol,Float64}, Base.OneTo
    v() = [1.0, 2.0, 3.0]; m() = [1.0 2.0; 3.0 4.0]; d() = Dict(:a => 1.0, :b => 2.0); st() = Set([1, 2]); w() = Vector{Float64}[[1.0], [2.0]]
    u() = Union{Missing,Int}[1, missing]; h1, hl = Base.IteratorSize(v()), Base.HasLength()
    calls = Any[(push!, v(), 4.0), (push!, v(), 4.0, 5.0), (push!, u(), missing), (pushfirst!, v(), 0.0), (insert!, v(), 2, 0.5), (append!, v(), v()), (pop!, v()), (popfirst!, v()),
        (deleteat!, v(), 1), (deleteat!, v(), [1, 2]), (deleteat!, v(), 1:2), (deleteat!, v(), [true, false, true]), (empty!, v()), (resize!, v(), 2), (fill!, v(), 0.0), (fill!, m(), 0.0),
        (copyto!, v(), v()), (copyto!, m(), [1.0, 2.0]), (copyto!, v(), 1, v(), 2, 1), (vcat, v()), (vcat, v(), v(), v()), (reverse, v()), (identity, 1), (identity, v()), (identity, Int),
        (copy, v()), (copy, m()), (deepcopy, v()), (deepcopy, w()), (deepcopy, d()), (deepcopy, Int), (deepcopy, sin), (zeros, F64, 2), (zeros, Int8, 0x02), (zeros, F64, 2, 3), (ones, F64, 2), (ones, Int, 2, 3),
        (getindex, v(), 1), (getindex, m(), 1, 2), (getindex, m(), 3), (getindex, m(), CartesianIndex(1, 2)), (getindex, fill(1.0)), (getindex, u(), 2), (getindex, v(), 0x01),
        (getindex, v(), 1:2), (getindex, v(), O(2)), (getindex, v(), 1:2:3), (getindex, v(), [1, 1]), (getindex, v(), [true, false, true]), (getindex, v(), trues(3)), (getindex, v(), :),
        (setindex!, v(), 1.0, 1), (setindex!, m(), 1.0, 1, 2), (setindex!, m(), 1.0, CartesianIndex(1, 2)), (iterate, v()), (iterate, m()), (iterate, F64[]), (iterate, v(), 2), (iterate, v(), 4), (iterate, m(), 4),
        (Base.indexed_iterate, v(), 1), (Base.indexed_iterate, v(), 2, 2), (length, v()), (length, m()), (length, d()), (length, st()), (size, v()), (size, m()), (size, m(), 1), (size, m(), 5),
        (first, v()), (last, v()), (lastindex, v()), (lastindex, m()), (eachindex, v()), (eachindex, m()), (similar, v()), (similar, m()),
        (Base._array_for, Int, v(), h1), (Base._array_for, Int, m(), Base.IteratorSize(m())), (Base._array_for, Int, 1:3, Base.HasShape{1}()), (Base._array_for, Int, O(3), Base.HasShape{1}()), (Base._array_for, Int, d(), hl),
        (getindex, d(), :a), (setindex!, d(), 3.0, :c), (push!, d(), :c => 3.0), (haskey, d(), :a), (haskey, d(), "a"),
        (get, d(), :a, nothing), (get, d(), "z", nothing), (get, d(), "z", Int), (get, () -> 1.5, d(), "z"), (get!, d(), :z, 1.0), (get!, () -> 1.5, d(), :z), (delete!, d(), :a), (delete!, d(), 1), (empty!, d()), (pop!, d(), :a),
        (iterate, d()), (iterate, D0()), (iterate, d(), last(iterate(d()))), (push!, st(), 3), (iterate, st()), (iterate, st(), last(iterate(st()))),
        (in, 1, [1, 2]), (in, 1.0, [1, 2]), (in, missing, [1]), (in, 1, Any[missing]), (in, "a", ["a"]), (in, 1, st()), (in, v(), st()), (in, :a, keys(d())), (in, 1, (1, 2)), (in, 3, 1:2),
        (any, isodd, [1, 2]), (all, isodd, Int[]), (any, [true, false]), (all, Union{Missing,Bool}[true, missing]), (any, isodd, (1, 2)), (all, isodd, 1:2),
        (sum, v()), (sum, m()), (sum, Float32[1]), (sum, F64[]), (sort, v()), (sort!, v()), (sort, w()), (partialsort, v(), 2),
        (LinearIndices, v()), (LinearIndices, m()), (eachindex, v(), v()), (firstindex, m()), (isassigned, v(), 9), (isassigned, m(), 1, 2), (checkbounds, v(), 1), (checkbounds, Bool, m(), 7, 1),
        (only, [1.0]), (only, fill(1.0)), (maximum, v()), (maximum, m()), (minimum, Int8[1, 2]), (maximum, u()), (repeat, v(), 2), (unique, v()), (unique, u()), (collect, v()), (collect, m()), (collect, F64, v()), (collect, F64, m()),
        (pairs, v()), (iterate, pairs(v())), (iterate, pairs(v()), last(iterate(pairs(v())))), (first, Iterators.reverse(v())), (last, Iterators.reverse(v())),
        (copy, d()), (merge, d()), (merge, d(), d()), (Dict, :a => 1.0), (Dict, :a => 1.0, :b => 2.0), (Dict, pairs(v())), (collect, d()), (keys, d()), (values, d()), (collect, keys(d())), (collect, values(d())),
        (iterate, keys(d())), (iterate, values(d())), (iterate, keys(D0())), (Set, v()), (Set, m()), (copy, st()), (collect, st()), (allunique, v()), (allequal, v()),
        (getindex, IdDict(1 => 2), 1), (get, IdDict(1 => 2), 3, nothing), (haskey, IdDict(1 => 2), 1), (delete!, IdDict(1 => 2), 1),
        (max, 1, 2), (min, "a", "b"), (clamp, 1.0, 2.0, 3.0), (cmp, "a", "b"), (cmp, 1.0, NaN), (isnothing, 1), (ismissing, missing), (==, 1), (isequal, missing), (<, 1.0), (in, v()),
        (string, 1), (string, :a), (string, Int), (string, SubString("ab", 1, 1)), (string, "a", 1), (string, 1, "a", :b), (string, 1, 2), (*, "a", 'b'), (*, 'a', 'b', "c"), (lpad, 1, 4), (rpad, "a", 4, '.'),
        (convert, String, SubString("ab", 1, 1)), (join, v(), ","), (join, (1, "a")), (join, devnull, v()), (parse, Int, "1"), (parse, F64, "1"), (tryparse, Int, "a"), (sizeof, Int), (isbitstype, Int), (nonmissingtype, Union{Int,Missing}),
        (objectid, v()), (minmax, 2, 1), (circshift, v(), 1), (circshift, m(), (1, 0)), (reshape, v(), 1, length(v())), (reshape, m(), length(m())), (splice!, v(), 1), (splice!, v(), 1:1),
        (extrema, v()), (extrema, m()), (findmax, v()), (findmin, v()), (view, v(), 1:1), (getindex, view(v(), 1:1), 1), (setindex!, view(v(), 1:1), 0.5, 1), (length, view(v(), 1:1)), (size, view(v(), 1:1)),
        (eachindex, view(v(), 1:1)), (lastindex, view(v(), 1:1)), (iterate, view(v(), 1:1)), (iterate, view(v(), 1:1), 2),
        (size, 1:3, 1), (size, trues(2, 2), 3), (collect, 1:3), (collect, trues(2, 2)), (collect, view(v(), 1:2)), (collect, CartesianIndices((2, 3))), (collect, CartesianIndices((1:2:3, 1:1))), (collect, Base.LogicalIndex([true, false])), (collect, Base.LogicalIndex([true false])), (collect, big(1):big(2)), (collect, 0.5:1.5), (last, 1:3), (last, trues(2)), (vcat, m(), m()), (hcat, m(), m()), (hcat, m(), [1.0, 2.0]), (hcat, [1.0, 2.0], m()),
        (permutedims, v()), (permutedims, m()), (vec, m()), (vec, v()), (reshape, m(), :), (reshape, m(), :, 2), (reshape, m(), 2, :), (unique!, v()), (union, v(), v()), (union, v()), (intersect, v(), v()), (setdiff, v(), v()), (union, u(), u()),
        (first, v(), 2), (last, v(), 9), (get, v(), 1, nothing), (get, v(), 9, nothing), (length, zip(v(), 1:2)), (length, enumerate(v())), (length, Iterators.reverse(m())),
        (round, Int, 1.5), (trunc, Int8, 1.5f0), (floor, BigInt, 1.5), (ceil, Int, big"1.5"), (round, Bool, 1.0)]
    # (a row that names a function's signature holds where the function keeps it: inference asks the function)
    unsure(v) = any(x -> missing, v)
    @test unsure([1]) === missing && Base.infer_return_type(unsure, (Vector{Int},)) === Union{Missing,Bool}
    for c in calls
        f, as = c[1], c[2:end]; T = Tuple{Core.Typeof(f), map(Core.Typeof, as)...}
        rows = Any[e for e in ccall(:jl_declared_signatures, Any, (Any,), f) if T <: e[1]]
        @test !isempty(rows)
        r = f(as...)
        for e in rows
            r isa Base.Compiler.declared_result_at(e[1], e[2], T) || println("NOT OF ITS ROW: ", nameof(f), as, " is a ", typeof(r), ", its row says ", Base.Compiler.declared_result_at(e[1], e[2], T))
            @test r isa Base.Compiler.declared_result_at(e[1], e[2], T)
        end
    end
end
