# The rows Base declares at its containers, and what follows from whose methods a call can run (../README.md, part 2), as small fully typed modules:
# each is right (`true`) or wrong at some type of its bound (`false`), and the check says so.
#   julia --project=<TraitWorld> rows.jl [noread]       (the engine on: gate n369; `noread`: the engine reads none of Julia's code at open values)
using TraitWorld
"noread" in ARGS && (ENV["VARIANT"] = "noread")
include(joinpath(@__DIR__, "..", "..", "engrev", "variant.jl"))
const FL = "T <: FloatLike"
const CASES = Any[
    # a value stored is converted: stated for the types, or refused
    true => "(f(v::Vector{T}, x::T)::Vector{T}) where {T} = push!(v, x)",
    true => "(f(v::Vector{T}, x::Int)::Vector{T}) where {T <: Arithmetic} = push!(v, x)",
    false => "(f(v::Vector{T}, x::String)::Vector{T}) where {T <: Arithmetic} = push!(v, x)",
    true => "(f(v::Vector{T}, x::Float64)::Nothing) where {$FL} = (v[1] = 2x; nothing)",
    false => "(f(v::Vector{T}, x::String)::Nothing) where {$FL} = (v[1] = x; nothing)",
    true => "mutable struct S{T}; x::T; n::Int; end\n(f(s::S{T}, y::T)::Nothing) where {T} = (s.x = y; s.n = 1; nothing)",
    false => "mutable struct S{T}; x::T; n::Int; end\n(f(s::S{T}, y::String)::Nothing) where {T} = (s.x = y; nothing)",
    true => "(f(v::Vector{T}, n::Int)::Vector{T}) where {$FL} = (w = zeros(T, n); copyto!(w, v); fill!(w, 1.0); w)",
    # reading a container
    true => "(f(v::Matrix{T})::T) where {T} = v[1, 2]",
    false => "(f(v::Matrix{T})::Int) where {T} = v[1, 2]",
    true => "(f(v::Vector{T})::Vector{T}) where {T} = v[1:2]",
    true => "(f(d::Dict{K,V}, k::K, v::V)::V) where {K,V} = (d[k] = v; haskey(d, k) ? d[k] : get(d, k, v))",
    false => "(f(d::Dict{K,V}, k::K)::V) where {K,V} = get(d, k, nothing)",
    true => "(f(d::Dict{K,V})::Vector{K}) where {K,V} = (o = K[]; for (k, v) in d; push!(o, k); end; o)",
    true => "(f(d::Dict{K,Vector{V}}, k::K, v::V)::Vector{V}) where {K,V} = push!(get!(() -> V[], d, k), v)",
    false => "(f(d::Dict{K,Vector{V}}, k::K, v::V)::Vector{V}) where {K,V} = push!(get!(() -> \"a\", d, k), v)",
    true => "(f(v::Vector{T})::Vector{T}) where {$FL} = sort(v)",
    # a tuple, a `Pair`
    true => "(f(a::A, b::B)::Tuple{B,A}) where {A,B} = (t = (a, b); (x, y) = t; (y, x))",
    false => "(f(a::A, b::B)::Tuple{A,A}) where {A,B} = (t = (a, b); (x, y) = t; (y, x))",
    true => "(f(a::A, b::B)::A) where {A,B} = (p = a => b; (x, y) = p; x)",
    # a comprehension, `sum`, `map`, `enumerate`, `zip`: the code read at an item
    true => "(f(v::Vector{T})::Vector{T}) where {$FL} = [x + x for x in v]",
    false => "(f(v::Vector{T})::Vector{Int}) where {$FL} = [x + x for x in v]",
    false => "(f(v::Vector{T})::Vector{T}) where {$FL} = [x.a for x in v]",
    true => "(f(v::Vector{T})::Vector{T}) where {$FL} = [x for x in v if x < zero(x)]",
    true => "(f(v::Vector{T})::Vector{T}) where {$FL} = [x + i for (i, x) in enumerate(v)]",
    true => "(f(v::Vector{T}, w::Vector{T})::T) where {$FL} = sum(a * b for (a, b) in zip(v, w))",
    true => "(f(v::Vector{T})::T) where {$FL} = sum(abs2, v)",
    false => "(f(v::Vector{T})::T) where {$FL} = sum(x -> x * \"a\", v)",
    true => "(f(v::Vector{T})::T) where {$FL} = maximum(x -> x + x, v)",
    false => "(f(v::Vector{T})::T) where {T} = sum(v)",
    true => "(f(v::Vector{T})::Vector{Vector{T}}) where {T} = map(x -> [x], v)",
    true => "(f(t::NTuple{3,Vector{T}})::NTuple{3,Vector{T}}) where {T} = map(copy, t)",
    # (with no item: of no type, at a member whose code always raises)
    false => "(f(v::Vector{T})::Int) where {T <: Base.Floatable} = (o = [Float64(x) for x in v]; o isa Vector{Float64} ? 1 : \"a\")",
    true => "(f(v::Vector{T})::Vector{Float64}) where {T <: Base.Floatable} = [Float64(x) for x in v]",
    # a test: `Bool` where the code says so
    true => "(f(v::Vector{T})::Bool) where {T} = any(isequal(v[1]), v)",
    true => "(f(v::Vector{T})::Bool) where {$FL} = any(x < zero(x) for x in v)",
    false => "(f(v::Vector{T})::Bool) where {T} = any(x -> 1, v)",
    false => "(f(v::Vector{T})::Bool) where {T} = all(missing_is, v)\n(missing_is(x::T)::Missing) where {T} = missing",
    true => "(f(v::Vector{T}, x::T)::Bool) where {T <: Base.Equatable} = x in v",
    false => "(f(v::Vector{T}, x::T)::Bool) where {T} = x in v",
    # a method of the module's own for its own type
    true => "struct RB{T}; v::Vector{T}; end\nBase.iterate(r::RB{T}, i::Int = 1) where {T} = i > length(r.v) ? nothing : (r.v[i], i + 1)\nBase.length(r::RB)::Int = length(r.v)\n" *
            "(f(r::RB{T})::Vector{T}) where {T} = (o = T[]; for (i, x) in enumerate(r); push!(o, x); end; o)",
    false => "struct RB{T}; v::Vector{T}; end\n(Base.push!(r::RB{T}, x::T)::RB{T}) where {T} = (push!(r.v, x); r)\n(f(r::RB{T}, x::String)::RB{T}) where {T} = push!(r, x)",
    # a number of the module's own made of an `Int` (`oftype`, `convert`): its own constructor
    true => "struct M{T<:FloatLike} <: Real; x::T; e::T; end\n(M{T}(n::Int)::M{T}) where {$FL} = M{T}(oftype(zero(T), n), zero(T))\n(f(a::M{T}, n::Int)::M{T}) where {$FL} = oftype(a, n)",
    false => "struct M{T<:FloatLike} <: Real; x::T; end\n(f(a::M{T}, n::String)::M{T}) where {$FL} = oftype(a, n)",
    false => "struct M{T<:FloatLike} <: Real; x::T; e::T; end\n(M{T}(n::Int)::M{T}) where {$FL} = M{T}(\"a\", zero(T))\n(f(a::M{T}, n::Int)::M{T}) where {$FL} = oftype(a, n)",
    # keywords
    true => "(g(v::Vector{T}; k::Int = 1)::T) where {$FL} = v[k]\n(f(v::Vector{T})::T) where {$FL} = g(v; k = 2)",
]
unwrap_(e) = e isa LoadError ? unwrap_(e.error) : e
bad = 0
for (i, (right, text)) in enumerate(CASES)
    e = Base.with_logger(Base.CoreLogging.NullLogger()) do
        try Base.invokelatest(include_string, Main, "module R$i\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n$text\nend"); nothing catch x; unwrap_(x) end
    end
    ok = right ? e === nothing : e isa TraitWorld.PackageCheckError
    ok || (global bad += 1; println("WRONG: ", right ? "refused" : "passes", ": ", last(split(text, '\n')), e === nothing ? "" : "\n   " * first(sprint(showerror, e), 600)))
end
println(isempty(ARGS) ? "" : "noread: ", length(CASES), " modules, ", bad, " wrong"); exit(bad == 0 ? 0 : 1)
