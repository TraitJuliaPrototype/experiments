# 754 in a program compiled ahead: an operation at the type at members, in arrays and of a family.
#     julia --project=<TraitWorld> attype_build.jl <path of the program to make>
using TraitWorld
@trait Cell begin Base.tryparse(::Type{Self}, s::String)::Union{Nothing,Self} end
@implement Cell Int
@implement Cell Float64
struct Bx{T}; x::T; end
Base.tryparse(::Type{Bx{T}}, s::String) where {T} = (x = tryparse(T, s); x === nothing ? nothing : Bx{T}(x))
@implement Cell Bx{T} where {T<:Cell}
@noinline function rdv(v::Vector{T}, s::String)::Bool where {T<:Cell}
    x = tryparse(T, s); x === nothing && return false
    push!(v, x); return true
end
@trait Col begin fill!_(c::Col, s::String)::Bool end
@implement Col Vector{T} where {T<:Cell} begin fill!_(c, s) = rdv(c, s) end
P(x...) = println(Core.stdout, x...)
function main(args::Vector{String})
    a, b, c = Int[], Float64[], Bx{Int}[]
    P(rdv(a, "1"), " ", rdv(a, "x"), " ", length(a), " ", a[1]); P(rdv(b, "1.5"), " ", b[1]); P(rdv(c, "7"), " ", c[1].x)
    cols = Col[a, b, c]
    for k in cols; P("a column: ", fill!_(k, "2"), " ", fill!_(k, "-")); end
    P(length(a), " ", length(b), " ", length(c), " ", b[2])
    return 0
end
isempty(ARGS) ? main(String[]) : make_executable(main, ARGS[1])
