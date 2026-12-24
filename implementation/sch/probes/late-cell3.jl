# late-cell3.jl: as late-cell2.jl, with a parametric trait (`CSVColumn{T}`) in TraitCSV's form; W chooses the order
W = get(ENV, "W", "a")
module M
using TraitWorld
export Col, Cell, pc
@trait Cell begin
    Base.tryparse(::Type{Self}, cell::SubString{String})::Union{Nothing, Self}
end
@implement Cell Int
@trait Col{T} begin
    T = eltype(Self)
    pc(c::Col)::Int
end
@implement Col{T} Vector{T} where {T <: Cell} begin
    pc(c) = 1
end
end
using .M, TraitWorld
struct Dose; mg::Float64; end
Base.tryparse(::Type{Dose}, s::AbstractString) = Dose(1.0)
store(c) = (v = Vector{Col}(undef, 1); v[1] = c; length(v))
notin(c) = typeof(c) <: Col
isin(c) = c isa Col
T1(c) = Base._setindex!(Vector{Col}(undef, 1), c, 1)
ask(f, x) = try; string(f(x))[1:min(end, 20)] catch e; string(nameof(typeof(e))) end
all_() = for f in (store, notin, isin, T1); print(f, ": ", ask(f, Dose[]), "  "); end
W == "a" && (all_(); println())
W == "b" && println("typeof <: Col asked alone: ", Vector{Dose} <: Col)
@implement Cell Dose
all_(); println(); println("the type query: ", Vector{Dose} <: Col, " ", Tuple{Vector{Col}, Vector{Dose}} <: Tuple{Array{T}, T} where T, " ", hasmethod(Base._setindex!, Tuple{Vector{Col}, Vector{Dose}, Int}))
