# project: TraitWorld
# Gate (compiler §4.9; E-1017): an alias stands for the types it names, not for a member of its trait: a printed union names each of its types.
using TraitWorld
@trait X begin; end
@trait G{T} begin; end
struct S end; @implement X S; @implement G{Int} S
const GI = G{Int}
const U = Union{X,S}
str(t) = sprint(show, t; context = :module => Main)
types = Any[Union{X,S}, Union{X,Nothing}, Union{S,X,Nothing}, GI, Union{G{Int},S}, Union{G{Int},S,Nothing}, Vector{Union{X,Nothing}}, Union{Vector{S},G{Int},S}]
for t in types
    @assert Core.eval(Main, Meta.parse(str(t))) === t "$(str(t)) is printed for another type"
end
@assert str(Union{X,S}) == "U" && str(Union{X,Nothing}) == "Union{Nothing, X}"
println("n409_a_union_is_printed_as_itself: OK")
