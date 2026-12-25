# Gate (stage ode, E-987, finding 919; traits §14.1): an operation of package A's trait, called by package B at B's own member of it, over an open
# parameter: typed by the contract, which B's own check holds the member to. A member that breaks the contract is refused at B.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n301_member_of_anothers_trait.jl
include("ode_programs.jl")
const SERIES = "A" => """
export Series, stamps, value
@trait Series{T} begin
    stamps(s::Series{T})::Vector{Float64}
    value(s::Series{T}, k::Int)::T
end
"""
right("own member", [SERIES, "B" => """
import ..A: stamps, value
export Rec, firststamp, whole
struct Rec{T}; t::Vector{Float64}; v::Vector{T}; end
@implement Series{T} Rec{T} where {T} begin
    stamps(s) = s.t
    value(s, k) = s.v[k]
end
firststamp(s::Rec)::Float64 = stamps(s)[1]
function whole(s::Rec{T})::Vector{T} where {T}
    out = T[]
    for k in eachindex(stamps(s)); push!(out, value(s, k)); end
    return out
end
"""], "firststamp(Rec{Int}([1.5], [3])) == 1.5 && whole(Rec{String}([1.0], [\"a\"])) == [\"a\"]")
wrong("a member whose operation returns another type", "B", r"value|contract|stamps", [SERIES, "B" => """
import ..A: stamps, value
export Rec, lastvalue
struct Rec{T}; t::Vector{Float64}; v::Vector{T}; w::Vector{String}; end
@implement Series{T} Rec{T} where {T} begin
    stamps(s) = s.t
    value(s, k) = s.w[k]
end
lastvalue(s::Rec{T}, v::Vector{T}) where {T} = (v[1] = value(s, 1); nothing)
"""])
wrong("an operation the member has none of", "B", r"stamps|value", [SERIES, "B" => """
import ..A: stamps, value
export Rec, firststamp
struct Rec{T}; t::Vector{Float64}; v::Vector{T}; end
firststamp(s::Rec)::Float64 = stamps(s)[1]
"""])
wrong("the operation's result taken for more than the contract says", "B", r"\+", [SERIES, "B" => """
import ..A: stamps, value
export Rec, twice
struct Rec{T}; t::Vector{Float64}; v::Vector{T}; end
@implement Series{T} Rec{T} where {T} begin
    stamps(s) = s.t
    value(s, k) = s.v[k]
end
twice(s::Rec{T}) where {T} = value(s, 1) + value(s, 1)
"""])
done("n301_member_of_anothers_trait")
