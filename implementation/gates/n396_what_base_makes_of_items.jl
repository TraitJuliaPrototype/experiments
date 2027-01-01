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
const PASS = [("", "(v::Vector{T})::Vector{T}", ANY, "collect(Iterators.reverse(v))"), ("", "(v::Vector{T})::Vector{Tuple{Int,T}}", ANY, "collect(enumerate(v))"),
    ("", "(v::Vector{T})::Vector{String}", ANY, "map(z -> string(z), v)"), ("", "(v::Vector{T})::Int", ANY, "count(z -> isequal(z, v[1]), v)"),
    ("", "(v::Vector{T})::Vector{T}", ANY, "filter(z -> !isequal(z, v[1]), v)"), ("", "(v::Vector{T})::Union{Nothing,Int}", ANY, "findfirst(z -> isequal(z, v[2]), v)"),
    ("", "(v::Vector{T})::Dict{T,Int}", ANY, "Dict(zip(v, 1:length(v)))"), ("", "(v::Vector{T})::T", ANY, "(z = iterate(v); z === nothing ? v[1] : z[1])"),
    ("", "(v::Vector{T})::Union{Nothing,T}", ANY, "(z = iterate([v[1], v[1]]); z === nothing ? nothing : z[1])"),
    ("<:Comparable", "(v::Vector{T})::Vector{T}", ANY, "sort(v)"), ("<:Comparable", "(v::Vector{T})::Vector{T}", ANY, "sort(v; rev = true)"),
    ("<:Comparable", "(v::Vector{T})::T", ANY, "maximum(v)"), ("<:Comparable", "(v::Vector{T})::T", ANY, "max(v[1], v[2])"),
    ("<:Comparable", "(v::Vector{T})::Vector{Int}", ANY, "sortperm(v)"), ("<:Base.Equatable", "(v::Vector{T})::Bool", ANY, "v == reverse(v)"),
    ("<:Base.Equatable", "(v::Vector{T})::Int", ANY, "something(findfirst(==(v[1]), v), 0)"),
    ("<:FloatLike", "(v::Vector{T})::T", Any[[2.5, 0.5]], "sum(z -> z * z, v)"), ("<:Arithmetic", "(v::Vector{T})::T", NUMBERS, "foldl(+, v; init = zero(T))"),
    ("<:Arithmetic", "(v::Vector{T})::Vector{T}", NUMBERS, "map(+, v, v)")]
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
@testset "refused: $body" for (sig, body, call) in [("(v::Vector{T})::Vector{T} where {T}", "sort(v)", "isless"), ("(v::Vector{T})::T where {T}", "maximum(v)", "isless"),
        ("(v::Vector{T})::T where {T}", "sum(v)", "+"), ("(v::Vector{T})::T where {T<:Arithmetic}", "sum(v)", "write `foldl(+, …)`"),
        ("(v::Vector{T})::T where {T<:IntegerLike}", "prod(v)", "write `foldl(*, …)`"), ("(v::Vector{T})::Vector{T} where {T<:Arithmetic}", "cumsum(v)", "write `accumulate(+, …)`"), ("(v::Vector{T})::Vector{T} where {T<:Arithmetic}", "sort(v)", "isless")]
    s = load("function f$sig\n    return $body\nend")
    @test s isa String && occursin(call, s) && occursin("(string:6)", s)
end
println("n396_what_base_makes_of_items: OK")
