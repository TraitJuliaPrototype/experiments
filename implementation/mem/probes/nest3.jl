# as nest2, wrapped twice: what the function made is wrapped again
using TraitWorld
@trait Src{U} begin; take_(s::Src{U}, i::Int)::U; end
struct Con{U}; u::U; end
take_(s::Con{U}, i::Int) where {U} = s.u
@implement Src{U} Con{U} where {U}
struct Idx; end
take_(s::Idx, i::Int) = i
@implement Src{Int} Idx
struct Twice{U, S <: Src{U}}; s::S; n::Int; end
take_(s::Twice{U}, i::Int) where {U} = take_(s.s, i * s.n)
@implement Src{U} Twice{U,S} where {U,S}
wrap!(out::Vector{Src{U}}, xs::Vector{Src{U}}) where {U} = (for x in xs; push!(out, Twice(x, 2)); push!(out, Twice(x, 3)); end; nothing)
run_(n::Int) = (out = Src{Int}[]; wrap!(out, Src{Int}[Con(7 + n), Idx()]); o2 = Src{Int}[]; wrap!(o2, out); sum(x -> take_(x, 5), o2))
function (@main)(args::Vector{String})
    println(Core.stdout, run_(length(args)))
    return 0
end
