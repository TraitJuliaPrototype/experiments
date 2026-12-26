# what a later method of each of the functions people define for a type of theirs costs a session whose checked module rests on them (finding 1026)
using TraitWorld
r1(x) = round(x; digits = 2)
t = @elapsed @eval module S; using TraitWorld; @enforce_fully_typed @trait_module; public sorted, rev, same, counts, joined, total
(sorted(v::Vector{K})::Vector{K}) where {K} = sort(v)
(rev(v::Vector{K})::Vector{K}) where {K} = reverse(v)
(same(a::K, b::K)::Bool) where {K <: Base.Equatable} = a == b
counts(v::Vector{String})::Dict{String,Int} = (d = Dict{String,Int}(); for x in v; d[x] = get(d, x, 0) + 1; end; d)
joined(v::Vector{Int})::String = join(v, ",")
total(v::Vector{Float64})::Float64 = sum(v)
end
println("the module's end ", r1(t), " s")
const DEFS = ["isless" => (n -> :(Base.isless(a::$n, b::$n)::Bool = a.x < b.x)), "==" => (n -> :(Base.:(==)(a::$n, b::$n)::Bool = a.x == b.x)), "hash" => (n -> :(Base.hash(a::$n, h::UInt)::UInt = hash(a.x, h))),
    "show" => (n -> :(Base.show(io::IO, a::$n) = print(io, a.x))), "convert" => (n -> :(Base.convert(::Type{$n}, x::Int)::$n = $n(x))), "+" => (n -> :(Base.:+(a::$n, b::$n)::$n = $n(a.x + b.x))),
    "length" => (n -> :(Base.length(a::$n)::Int = a.x)), "iterate" => (n -> :(Base.iterate(a::$n, i::Int = 1) = i > a.x ? nothing : (i, i + 1))), "getindex" => (n -> :(Base.getindex(a::$n, i::Int)::Int = i))]
k = 0
for round_ in 1:2, (nm, d) in DEFS
    global k += 1; n = Symbol(:No, k); @eval struct $n; x::Int; end
    ex = d(n); s = @elapsed @eval $ex
    println("round $round_, ", rpad(nm, 9), lpad(r1(s), 7), " s")
end
