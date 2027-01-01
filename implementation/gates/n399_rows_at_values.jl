# Gate (E-1016, compiler §6.8): each row of Base's (a declared signature, `base/declared.jl`) is what Julia's functions answer at values. Where n86 reads the methods' code,
# which at an abstract signature often says no more than `Any`, this calls each function that has a row at the shapes of arguments below, for item types that are concrete,
# small integers, unions with `missing` or `nothing`, abstract, and types themselves. What a call returns lies within every row that takes the call; a call may raise.
# A wrong row shows at a container of an abstract type: `pop!(d::Dict{Any,Any})` is a pair of its values' own types, no `Pair{Any,Any}`.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n399_rows_at_values.jl [<shard> <of>]      four item types, four minutes; with a shard's number: every item type, a part of the functions (16 shards with -O0: three minutes)
using Test, TraitWorld, Random
const CC = Base.Compiler
const SHARD = length(ARGS) == 2 ? parse.(Int, (ARGS[1], ARGS[2])) : nothing
@trait_module
@trait Sided begin
    sides(s::Sided)::Int
end
struct Square; n::Int; end
struct Triangle; n::Int; end
sides(s::Square)::Int = 4
sides(s::Triangle)::Int = 3
@implement Sided Square
@implement Sided Triangle
const ALL = Any[Sided[Square(1), Triangle(2), Square(3)], [1, 2, 3], [1.5, 2.5, 0.5], Int8[1, 2, 3], [true, false, true], ["b", "a", "c"], ['a', 'b', 'c'], big.([1, 2, 3]), [1//2, 1//3, 2//1], [:a, :b, :c], [[1], [2, 3], [4]], [1 => "a", 2 => "b", 3 => "c"], [(1, "a"), (2, "b"), (0, "c")],
    Union{Int, Missing}[1, missing, 3], Option{Int}[1, missing, 3], Union{Int, Nothing}[nothing, 2, 3], [missing, missing, missing], Any[1, "a", missing], Any[1, 2.5, 3//2], Any[nothing, Some(1), :a], Real[1, 2.5, true], Integer[1, big(2), true], AbstractString["a", SubString("bc", 1, 1), "d"],
    Any[Int, String, 1], DataType[Int, String, Float64], Vector[[1], ["a"], Any[2]], Union{Int, String}["a", 1, 2]]
# (an array of a trait's members, of small integers, of any values with a `missing`, of a union)
const ITEMS = SHARD === nothing ? Any[X for X in ALL if eltype(X) in (Int8, Any, Union{Int, Missing}, Sided) && !(X[1] isa Type || X[2] isa Some || X[2] === 2.5)] : ALL
const KEYS = Any[["k", "l", "m"], Any[1, "l", :m], Union{Int, Symbol}[1, :l, 3]]
fresh(X, K) = (T = eltype(X); S = eltype(K); m() = reshape(T[X[1], X[2], X[3], X[3], X[1], X[2]], 2, 3);
    Dict{String,Any}("T" => T, "v" => copy(X), "w" => reverse(X), "u" => X[1:2], "o" => T[], "m" => m(), "q" => m(), "s" => Set{T}(X), "h" => Set{T}(X[1:1]), "d" => Dict{S,T}(K[1] => X[1], K[2] => X[2]), "e" => Dict{S,T}(K[2] => X[3]), "g" => Dict{S,T}(K[3] => X[1]),
        "p" => Pair{S,T}(K[1], X[1]), "r2" => Pair{T,T}(X[1], X[2]), "k" => K[1], "l" => K[3], "x" => X[1], "y" => X[2], "z" => X[3], "i" => 1, "j" => 2, "0" => 0, "-" => -1, "I" => CartesianIndex(1, 2), "r" => 1:2, "R" => Base.OneTo(2), "S" => 1:2:3, "b" => [true, false, true], "B" => BitVector([true, false, true]), "a" => [1, 2], ":" => Colon(),
        "n" => nothing, "D" => (2, 1), "N" => String, "1/2" => 1.5, "vv" => Vector{T}[copy(X), X[1:2], T[]], "ww" => Vector{T}[copy(X), copy(X)], "V" => view(copy(X), 1:2), "C" => view(m(), :, 1), "L" => view(m(), 1, :), "M" => view(m(), :, 1:2), "cs" => eachcol(m()), "rs" => eachrow(m()), "ps" => Iterators.partition(copy(X), 2),
        "ks" => keys(Dict{S,T}(K[1] => X[1])), "vs" => values(Dict{S,T}(K[1] => X[1])), "vr" => Iterators.reverse(copy(X)), "ve" => enumerate(copy(X)), "vz" => zip(copy(X), 1:3), "vp" => pairs(copy(X)), "t" => (X[1], X[2]), "io" => IOBuffer(), "st" => "ab", "hc" => hcat, "vc" => vcat, "lin" => LinearIndices(copy(X)),
        "F1" => x -> x, "F2" => x -> isequal(x, x), "F3" => (x, y) -> x, "F0" => () -> X[2], "P" => (S, X[1]),
        "A" => reshape(T[X[1], X[2], X[3], X[3], X[1], X[2]], 2, 1, 3), "x1" => X[1:1], "r1" => 1:1, "rng" => Xoshiro(1), "H1" => Base.HasShape{1}(), "H2" => Base.HasShape{2}(), "HL" => Base.HasLength()))
const ONE = split("v m s d p x t T o V C L M cs rs ps ks vs vr ve vz vp lin r st ww vv")
const SHAPES = [[[a] for a in ONE]; [[a, b] for a in ONE for b in split("v w u o x y i j 0 - r R S b B a : k l s h e d p r2 D N T t st I vv ww V n F1")]; [["F1", a] for a in ONE]; [["F2", a] for a in ONE]; [["F3", a] for a in ONE]; [["hc", "ww"], ["vc", "vv"], ["vc", "ww"]]; [[a, b] for a in ("x", "k", "T", "io", "N", "i") for b in ONE];
    [split(a, ',') for a in split("m,:,i m,i,: m,r,i m,i,r m,r,r m,r,: m,:,r m,:,: m,i,j m,i,I m,a,: m,:,b m,B,: m,S,i m,x,i,j m,w,:,i m,w,i,: m,q,:,: m,q,r,: m,x,: m,w,: v,x,i v,w,r v,u,a v,w,b v,x,r v,w,: v,i,x v,i,j v,w,u v,w,s s,h,v v,u,h s,h,h d,e,g d,k,x d,x,k d,k,n d,l,y d,k,i F0,d,k F0,d,l F0,d,l,i F3,d,e F3,d,e,g x,y,z x,y,x T,i,j T,i,i N,i,j v,N,i m,N,i m,N,D m,i,j,i v,i,x,y v,r2,r2 v,r2 v,i,1/2 v,0,x v,j,w,i,i v,j,w,i m,q,i,j V,x,i C,x,i M,x,i,j M,i,j x,i,j st,x,y x,st,y io,x,y io,p,p v,1/2 u,m rng,v rng,v,i v,D m,D o,T N,v,H1 N,m,H2 N,V,H1 N,r,H1 N,cs,H1 N,d,HL x1 u,i,j m,x1,r1,i v,N,i,j")];
    # (a part of an array of three dimensions, and a store into one: each place a number or a range)
    [[[a..., ix[1:n]...] for a in (["A"], ["A", "x1"]) for n in 1:3 for ix in vec(collect(Iterators.product(("i", "r1"), ("i", "r1"), ("i", "r1"))))]...]]
declared = Any[]
for name in names(Base; all = true)
    isdefinedglobal(Base, name) || continue
    f = getglobal(Base, name)
    (f isa Function || (f isa Type && !(f <: Function))) || continue
    ds = ccall(:jl_declared_signatures, Any, (Any,), f)
    ds isa Core.SimpleVector && !any(x -> x[1] === f, declared) && push!(declared, (f, ds))
end
push!(declared, (Iterators.partition, ccall(:jl_declared_signatures, Any, (Any,), Iterators.partition)))
callable(@nospecialize(s)) = any(p -> occursin("Callable", string(p)), (Base.unwrap_unionall(s)::DataType).parameters)
const met, wrong, calls = IdSet{Any}(), Dict{Any,Any}(), Ref(0)
function check()
    for (i, (f, ds)) in enumerate(declared)
        SHARD === nothing || i % SHARD[2] == SHARD[1] || continue
        rows = Any[e for e in ds if e[3] !== :owed && !callable(e[1])]
        F = f isa Type ? Type{f} : typeof(f)
        # (a row for floats alone)
        float = SHARD === nothing && any(e -> occursin("FloatLike", string(e[1])), rows) ? Any[[1.5, 2.5, 0.5]] : Any[]
        for X in Any[ITEMS; float], K in (eltype(X) === Any ? KEYS[1:2] : KEYS[1:1])
            all = fresh(X, K)
            for s in SHAPES
                at(e, ts) = Tuple{F, ts...} <: e[1]
                ts = Any[Core.Typeof(all[String(a)]) for a in s]
                mine = Any[e for e in rows if at(e, ts)]
                isempty(mine) && continue
                args = (a = fresh(X, K); Any[a[String(x)] for x in s])
                r = try Some(f(args...)) catch; continue end
                calls[] += 1
                for e in mine
                    push!(met, e)
                    R = CC.declared_result_at(e[1], e[2], Tuple{F, ts...})
                    something(r) isa R || get!(wrong, (f, e[6]), (join(s, ", "), ts, "a $(typeof(something(r)))", "declared $R"))
                end
            end
        end
    end
end
@testset "Base's rows at values" begin
    redirect_stdio(() -> Base.invokelatest(check); stdout = devnull, stderr = devnull)
    for ((f, l), w) in wrong; println("WRONG ROW: ", f, " (declared.jl:", l, ") ", join(w, " | ")); end
    @test isempty(wrong)
    all_rows = [(f, e) for (f, ds) in declared for e in ds if e[3] !== :owed && !callable(e[1])]
    # (a row at one of Julia's containers is met by a call; the others say what a function of numbers, text or a stream gives)
    container(@nospecialize(p)) = (q = Base.unwrap_unionall(Base.unwrapva(p)); q isa DataType && q.name in (Array.body.body.name, Dict.body.body.name, Set.body.name))
    unmet = [(f, e[1]) for (f, e) in all_rows if !(e in met) && any(container, (Base.unwrap_unionall(e[1])::DataType).parameters)]
    SHARD === nothing && foreach(x -> println("NOT MET BY A CALL: ", x), unmet)
    @test SHARD !== nothing || isempty(unmet)
    println(length(all_rows), " rows, ", length(met), " met by ", calls[], " calls; not met: ", join(sort(unique(string(f, ":", e[6]) for (f, e) in all_rows if !(e in met))), " "))
    @test SHARD !== nothing || calls[] > 20000
end
