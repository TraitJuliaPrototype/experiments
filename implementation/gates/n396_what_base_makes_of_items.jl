# project: TraitWorld
# Gate (E-1016, stage noread; traits §10.4, §14): what Base makes of a container's items and of two values is known to the check by the calls it makes of them,
# each asked as any call at an open value is. Each function below passes in a fully typed package, and at each type here returns what it declares; where the
# bound does not state a call that is made, it is refused.
#     julia --project=<TraitWorld> n396_what_base_makes_of_items.jl
using Test, TraitWorld
const N = Ref(0)
load(t) = (N[] += 1; M = Symbol(:M, N[]); try
    include_string(Main, string("module ", M, "\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n", t, "\nend")); Base.invokelatest(getglobal, Main, M)
catch e
    while e isa LoadError; e = e.error; end
    sprint(showerror, e)
end)
struct Card; n::Int; end
Base.isless(a::Card, b::Card)::Bool = a.n < b.n
Base.:(==)(a::Card, b::Card)::Bool = a.n == b.n
Base.hash(a::Card, h::UInt)::UInt = hash(a.n, h)
@implement Comparable Card
@implement Base.Equatable Card
const ANY = Any[[3, 1, 2], [2.5, 0.5], ["b", "a"], [Card(2), Card(1)]]
const NUMBERS = Any[[3, 1, 2], [2.5, 0.5], [big(2), big(1)]]
const PASS = [("<:Comparable", "(v::Vector{T})::Bool", ANY, "isless((v[1], 1), (v[2], 1))"), ("<:Comparable", "(v::Vector{T})::Bool", ANY, "isless(v[1] => 1, v[2] => 1)"), ("<:Comparable", "(v::Vector{T})::Bool", ANY, "isless(v, [v[1]])"),
    ("<:Comparable", "(v::Vector{T})::Tuple{T,Int}", ANY, "maximum(z -> (z, 1), v)"), ("<:Comparable", "(v::Vector{T})::Vector{Tuple{T,Int}}", ANY, "sort(Tuple{T,Int}[(z, 1) for z in v])"),
    ("<:Arithmetic", "(v::Vector{T})::Vector{T}", NUMBERS, "zeros(T, 2)"), ("<:Arithmetic", "(v::Vector{T})::Matrix{T}", NUMBERS, "ones(T, (2, 3))"), ("", "(v::Vector{T})::Matrix{T}", ANY, "hcat(v, v)"), ("", "(v::Vector{T})::Matrix{T}", ANY, "[hcat(v, v) v]"),
    ("", "(v::Vector{T})::Vector{T}", ANY, "collect(Iterators.reverse(v))"), ("", "(v::Vector{T})::Vector{Tuple{Int,T}}", ANY, "collect(enumerate(v))"),
    ("", "(v::Vector{T})::Vector{String}", ANY, "map(z -> string(z), v)"), ("", "(v::Vector{T})::Int", ANY, "count(z -> isequal(z, v[1]), v)"),
    ("", "(v::Vector{T})::Vector{T}", ANY, "filter(z -> !isequal(z, v[1]), v)"), ("", "(v::Vector{T})::Union{Nothing,Int}", ANY, "findfirst(z -> isequal(z, v[2]), v)"),
    ("", "(v::Vector{T})::Dict{T,Int}", ANY, "Dict(zip(v, 1:length(v)))"), ("", "(v::Vector{T})::T", ANY, "(z = iterate(v); z === nothing ? v[1] : z[1])"),
    ("", "(v::Vector{T})::Union{Nothing,T}", ANY, "(z = iterate([v[1], v[1]]); z === nothing ? nothing : z[1])"),
    ("<:Comparable", "(v::Vector{T})::Vector{T}", ANY, "sort(v)"), ("<:Comparable", "(v::Vector{T})::Vector{T}", ANY, "sort(v; rev = true)"),
    ("<:Comparable", "(v::Vector{T})::T", ANY, "maximum(v)"), ("<:Comparable", "(v::Vector{T})::T", ANY, "max(v[1], v[2])"),
    ("<:Comparable", "(v::Vector{T})::Vector{Int}", ANY, "sortperm(v)"), ("<:Base.Equatable", "(v::Vector{T})::Bool", ANY, "v == reverse(v)"),
    ("<:Base.Equatable", "(v::Vector{T})::Int", ANY, "something(findfirst(==(v[1]), v), 0)"),
    ("<:FloatLike", "(v::Vector{T})::T", Any[[2.5, 0.5]], "sum(z -> z * z, v)"), ("<:Arithmetic", "(v::Vector{T})::T", NUMBERS, "foldl(+, v; init = zero(T))"),
    ("<:Arithmetic", "(v::Vector{T})::Vector{T}", NUMBERS, "map(+, v, v)"),
    # a comprehension over Julia's lazy containers, typed and not; a container made of another's items
    ("", "(v::Vector{T})::Vector{Tuple{Int,T}}", ANY, "Tuple{Int,T}[(i, z) for (i, z) in enumerate(v)]"), ("", "(v::Vector{T})::Vector{T}", ANY, "T[a for (a, b) in zip(v, 1:length(v)) if b > 1]"),
    ("", "(v::Vector{T})::Vector{T}", ANY, "T[z for z in Iterators.reverse(v)]"), ("", "(v::Vector{T})::Vector{Int}", ANY, "[i for (i, z) in enumerate(v) if isequal(z, v[1])]"),
    ("", "(v::Vector{T})::Vector{T}", ANY, "T[z for x in (v, v) for z in x]"),
    ("", "(v::Vector{T})::Vector{Tuple{T,Int}}", ANY, "[(x, y) for x in v for y in 1:2]"), ("", "(v::Vector{T})::Matrix{Tuple{T,T}}", ANY, "Tuple{T,T}[(x, y) for x in v, y in v]"),
    ("", "(v::Vector{T})::Matrix{Tuple{T,T}}", ANY, "[(x, y) for x in v, y in v]"), ("", "(v::Vector{T})::Vector{T}", ANY, "collect(Iterators.flatten([v, v]))"),
    ("", "(v::Vector{T})::Dict{T,Int}", ANY, "Dict{T,Int}(z => i for (i, z) in enumerate(v))"), ("", "(v::Vector{T})::Set{T}", ANY, "Set{T}(z for z in v if isequal(z, z))"),
    ("", "(v::Vector{T})::Vector{Union{T,Nothing}}", ANY, "Vector{Union{T,Nothing}}(v)"), ("", "(v::Vector{T})::Pair{T,Int}", ANY, "Pair{T,Int}(v[1], 1)")]
@testset "$body" for (bound, sig, vs, body) in PASS
    M = load("function f$sig where {T$bound}\n    return $body\nend")
    @test M isa Module
    M isa Module && for v in vs
        R = Base.invokelatest(M.f, v)
        plain = Base.invokelatest(Core.eval(Main, Meta.parse("v -> (T = eltype(v); $body)")), v)
        @test isequal(R, plain)
    end
end
# at known types a comprehension's array is what the build makes of it, with no item too: one method takes it
@testset "at known types: $body" for body in ("g([zeros(k) for k in w], [zeros(k) for k in w])", "g(map(k -> zeros(k), w), map(k -> zeros(k), w))")
    M = load("g(x::Vector{Vector{Float64}}, y::Vector{Vector{Float64}})::Int = length(x) + length(y)\nfunction f(w::Vector{Int}, v::Vector{T})::Int where {T}\n    return $body\nend")
    @test M isa Module && Base.invokelatest(M.f, [1, 2], ["a"]) === 4 && Base.invokelatest(M.f, Int[], ["a"]) === 0
end
# the rest of a call's arguments, a tuple of any length
@testset "x::T...: $body" for (bound, R, body) in [("", "T", "x[1]"), ("", "T", "last(x)"), ("", "Tuple{T,T}", "(a, b) = x; (b, a)"), ("", "Bool", "isempty(x)"), ("", "Vector{T}", "T[z for z in x]"),
        ("", "Vector{Tuple{Int,T}}", "Tuple{Int,T}[(i, z) for (i, z) in enumerate(x)]"), ("", "Tuple", "map(z -> (z, 1), x)"), ("<:Comparable", "T", "maximum(x)"), ("", "Set{T}", "Set(x)"), ("", "String", "join(x, \",\")")]
    M = load("function f(x::T...)::$R where {T$bound}\n    $body\nend")
    @test M isa Module
    M isa Module && for v in ANY
        @test isequal(Base.invokelatest(M.f, v[1], v[2]), Base.invokelatest(Core.eval(Main, Meta.parse("function (x...); T = typeof(x[1]); $body; end")), v[1], v[2]))
    end
end
@testset "refused: $body" for (sig, body, call) in [("(v::Vector{T})::Vector{T} where {T}", "sort(v)", "isless"), ("(v::Vector{T})::T where {T}", "maximum(v)", "isless"),
        ("(v::Vector{T})::T where {T}", "sum(v)", "+"), ("(v::Vector{T})::T where {T<:Arithmetic}", "sum(v)", "write `foldl(+, …)`"),
        ("(v::Vector{T})::T where {T<:IntegerLike}", "prod(v)", "write `foldl(*, …)`"), ("(v::Vector{T})::Vector{T} where {T<:Arithmetic}", "cumsum(v)", "write `accumulate(+, …)`"), ("(v::Vector{T})::Vector{T} where {T<:Arithmetic}", "sort(v)", "isless"),
        # (tuples, pairs and vectors are in the order of their items; what an array is filled with is asked of its type)
        ("(v::Vector{T})::Bool where {T}", "isless((v[1], 1), (v[2], 1))", "isless"), ("(v::Vector{T})::Bool where {T}", "isless(v[1] => 1, v[2] => 1)", "isless"), ("(v::Vector{T})::Bool where {T}", "isless(v, [v[1]])", "isless"),
        ("(v::Vector{T})::Tuple{T,Int} where {T}", "maximum(z -> (z, 1), v)", "isless"), ("(v::Vector{T})::Vector{Tuple{T,Int}} where {T}", "sort(Tuple{T,Int}[(z, 1) for z in v])", "isless"), ("(d::Dict{Int,T})::Pair{Int,T} where {T}", "maximum(d)", "isless"),
        ("(v::Vector{T})::Vector{T} where {T}", "zeros(T, 2)", "zero"), ("(v::Vector{T})::Matrix{T} where {T<:Comparable}", "ones(T, 2, 2)", "one"),
        # (what a constructor is given is converted to what the container holds)
        ("(v::Vector{T}, s::Vector{String})::Set{T} where {T}", "Set{T}(s)", "convert"), ("(v::Vector{T}, s::Vector{String})::Vector{T} where {T}", "Vector{T}(s)", "convert"), ("(v::Vector{T})::Dict{T,Int} where {T}", "Dict{T,Int}(1 => 2)", "convert"),
        ("(v::Vector{T})::Dict{T,Int} where {T}", "Dict{T,Int}(1 => 2 for z in v)", "convert"), ("(v::Vector{T})::Pair{T,Int} where {T}", "Pair{T,Int}(1, 1)", "convert"), ("(v::Vector{T})::Vector{T} where {T}", "T[1 for z in v if isequal(z, z)]", "convert"),
        ("(v::Vector{T})::Vector{Int} where {T}", "Vector{Int}(v)", "convert"), ("(v::Vector{T})::Vector{T} where {T}", "T[z for z in v if z]", "collect"),
        # (an `Option` is one value to a variable, and Base takes what it holds)
        ("(v::Vector{T})::Vector{T} where {T}", "collect(skipmissing(v))", "may be an `Option`"), ("(v::Vector{T})::Union{T,Int} where {T}", "coalesce(v[1], 0)", "may be an `Option`"),
        # (a function that the call itself gives, at known items it does not take: no build is sure that there is an item)
        ("(v::Vector{T})::Int where {T}", "length(map(sqrt, [\"a\"]))", "`map` calls `sqrt(::String)`"), ("(v::Vector{T})::Nothing where {T}", "foreach(sqrt, [\"a\"])", "`foreach` calls `sqrt(::String)`"),
        ("(v::Vector{T})::String where {T}", "foldl(+, [\"a\", \"b\"])", "`foldl` calls `+(::String, ::String)`"), ("(v::Vector{T})::Int where {T}", "get(abs, Dict(1 => 2), 3)", "`get` calls `abs()`")]
    s = load("function f$sig\n    return $body\nend")
    @test s isa String && occursin(call, s) && occursin("(string:6)", s)
end
# a variable bounded by a trait is one type, where it stands at arguments alone too: what is made of its values names it
@testset "$sig = $body" for (sig, body) in [("(x::T, y::T)::Vector{T}", "[x, y]"), ("(x::T, y::T)::Vector{T}", "T[x, y]"), ("(x::T)::Dict{T,Int}", "Dict{T,Int}(x => 1)"), ("(x::T, y::T)::Set{T}", "Set([x, y])"), ("(x::T)::Base.RefValue{T}", "Ref(x)"), ("(x::T)::Base.RefValue{T}", "Ref{T}(x)"),
        ("(x::T)::Pair{String,T}", "\"a\" => x"), ("(x::T)::Dict{String,T}", "Dict(\"a\" => x)"), ("(x::T, n::Int)::Vector{T}", "fill(x, n)"), ("(x::T, y::T)::Bool", "any(z -> isequal(z, x), map(identity, [x, y]))")], bound in ("Shape", "Base.Equatable")
    @test load("@trait Shape begin\n area(s::Shape)::Float64\nend\nfunction f$sig where {T<:$bound}\n    return $body\nend") isa Module
end
@testset "a value of a trait: $sig = $body" for (sig, body) in [("(x::Shape, y::Shape)::Vector{Shape}", "Shape[x, y]"), ("(x::Shape)::Base.RefValue{Shape}", "Ref{Shape}(x)"), ("(x::Shape)::Pair{String,Shape}", "\"a\" => x"), ("(x::Shape)::Dict{String,Shape}", "Dict(\"a\" => x)"), ("(v::Vector{Shape})::Vector{Shape}", "sort(v; by = area)")]
    @test load("@trait Shape begin\n area(s::Shape)::Float64\nend\nfunction f$sig\n    return $body\nend") isa Module
end
# what an array of `Option`s holds
@testset "Option: $sig = $body" for (sig, v, body) in [("(v::Vector{Option{T}})::Vector{T}", Option{Int}[1, missing, 3], "collect(skipmissing(v))"), ("(v::Vector{Option{T}})::Vector{T}", Option{String}["a", missing], "T[z for z in skipmissing(v)]"),
        ("(v::Vector{Union{T,Missing}})::Vector{T}", [1, missing], "collect(skipmissing(v))"), ("(v::Vector{Option{T}})::Vector{T}", Option{Int}[1, missing, 3], "T[coalesce(x, v[1][]) for x in v]"), ("(v::Vector{Union{T,Missing}})::Vector{T}", [1, missing], "(z = collect(skipmissing(v)); T[coalesce(x, z[1]) for x in v])")]
    M = load("function f$sig where {T}\n    return $body\nend")
    @test M isa Module
    M isa Module && @test Base.invokelatest(M.f, v) == Base.invokelatest(Core.eval(Main, Meta.parse("v -> (T = eltype(v) <: Option ? fieldtype(eltype(v), 1) : Int; T = nonmissingtype(T); $body)")), v)
end
@testset "Random: $body" for (sig, body, ok) in [("(v::Vector{T})::T", "rand(v)", true), ("(r::Xoshiro, v::Vector{T})::Vector{T}", "shuffle(r, v)", true), ("(r::Xoshiro, v::Vector{T})::Vector{T}", "rand(r, v, 2)", true), ("(v::Vector{T})::T", "rand(\"a\", v)", false)]
    M = load("using Random\nfunction f$sig where {T}\n    return $body\nend")
    @test M isa (ok ? Module : String)
end
@testset "an item of a tuple" for (bound, R) in [("Base.Equatable", "Bool"), ("IntegerLike", "Bool"), ("Any", "Base.BoolLike")]
    @test load("function f(x::T, y::T)::$R where {T<:$bound}\n    return x in (y, x)\nend") isa Module
end
println("n396_what_base_makes_of_items: OK")
