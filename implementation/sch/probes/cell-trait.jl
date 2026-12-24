# cell-trait.jl: can a column type's membership follow from its cell type's? (a trait whose receiver is a type; families bounded by it)
module M
using TraitWorld
@trait_module
export Col, Cell, pc!
@trait Cell begin
    Base.tryparse(::Type{Self}, cell::SubString{String})::Union{Nothing, Self}
end
@implement Cell Int
@implement Cell Float64
@trait Col begin
    pc!(c::Col, s::String, a::Int, b::Int)::Bool
end
@implement Col Vector{T} where {T <: Cell} begin
    pc!(c, s, a, b) = (x = tryparse(T, SubString(s, a, b)); x === nothing ? false : (push!(c, x); true))
end
@implement Col Vector{Union{Missing, T}} where {T <: Cell} begin
    pc!(c, s, a, b) = b < a ? (push!(c, missing); true) :
        (x = tryparse(T, SubString(s, a, b)); x === nothing ? false : (push!(c, x); true))
end
@implement Col Vector{String} begin
    pc!(c, s, a, b) = (push!(c, String(SubString(s, a, b))); true)
end
@implement Col Vector{Union{Missing, String}} begin
    pc!(c, s, a, b) = (push!(c, b < a ? missing : String(SubString(s, a, b))); true)
end
function fill1(@specialize(c::Col), s::String, rs::Vector{UnitRange{Int}})::Int
    for k in eachindex(rs); pc!(c, s, first(rs[k]), last(rs[k])) || return k; end
    return 0
end
end
using .M, TraitWorld
struct Dose; mg::Float64; end
Base.tryparse(::Type{Dose}, s::AbstractString) = (endswith(s, " mg") || return nothing; x = tryparse(Float64, chop(s; tail = 3)); x === nothing ? nothing : Dose(x))
@implement Cell Dose
for T in (Int, Float64, String, Dose, Union{Missing, Int}, Union{Missing, Dose}, Union{Missing, String}, Any)
    println(T, " ", Vector{T} <: Col)
end
v = Union{Missing, Dose}[]; println(M.fill1(v, "1.5 mg", [1:6, 1:0]), " ", v)
v = Dose[]; println(M.fill1(v, "1.5 mg", [1:6, 1:0]), " ", v)
v = Int[]; println(M.fill1(v, "12", [1:1, 1:2]), " ", v)
v = String[]; println(M.fill1(v, "12", [1:1, 1:2, 1:0]), " ", v)
println(Base.return_types(M.fill1, (Vector{Dose}, String, Vector{UnitRange{Int}})))
