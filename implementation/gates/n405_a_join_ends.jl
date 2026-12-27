# project: TraitWorld
# Gate (compiler §4.9; E-1017): a join reads declared supertypes, and ends. Two members of a trait, one by its definition and one by
# `@implement`: the join is what v1.13.2 says of the two types with no memberships. On a build without the rule `typejoin(S, D)`
# walks S's supertypes for the trait, which is not among them, and does not end: the gate runs into its time limit.
using TraitWorld
@trait X begin; end
@trait Y <: X begin; end
@trait Z begin; end
struct S end;      @implement X S; @implement Z S
struct D <: X end; @implement X D
struct E <: X end; @implement X E
struct F <: Y end; @implement Y F; @implement X F
struct P{T} end
@noinline val(x) = Base.inferencebarrier(x)
join(a, b) = typejoin(val(a), val(b))
@assert join(S, D) === join(D, S) === Any
@assert join(D, E) === X                                   # both by definition: declared
@assert join(S, X) === join(X, S) === Any                  # a member by `@implement` and its trait
@assert join(F, D) === join(D, F) === Any                  # a supertrait is a membership too
@assert join(Tuple{S,Int}, Tuple{D,Int}) === Tuple{Any,Int}
@assert join(All{X,Z}, D) === join(D, All{X,Z}) === Any
@assert join(All{X,Z}, X) === X
@assert join(P{Union{X,S}}, P{X}) === P                    # above both: a membership makes no two types equal
# the forms a user writes
@assert [S(), D()] isa Vector{Any} && [D(), S()] isa Vector{Any} && [D(), E()] isa Vector{X}
@assert X[S(), D()] isa Vector{X}
@assert map(identity, Any[S(), D()]) isa Vector{Any}
@assert collect(x for x in Any[S(), D()]) isa Vector{Any}
@assert [x for x in Any[S(), D()]] isa Vector{Any}
@assert identity.(Any[S(), D()]) isa Vector{Any}
# over a vector of the trait: inference knows the elements are in X, their join is not X, and no assertion says so
@assert map(identity, X[S(), D()]) isa Vector{Any} && map(identity, X[D(), S()]) isa Vector{Any} && map(identity, X[D(), E()]) isa Vector{X}
@assert [x for x in X[S(), D()]] isa Vector{Any} && identity.(X[S(), D()]) isa Vector{Any} && map(x -> (x, 1), X[S(), D()]) isa Vector{Tuple{Any,Int}}
@assert [x for x in X[S(), D()] if true] isa Vector{Any} && map(identity, X[]) isa Vector{X}
@assert Dict("a" => S(), "b" => D()) isa Dict{String,Any}
@assert vcat([S()], [D()]) isa Vector{Any} && vcat(S(), D()) isa Vector{Any}
@assert unique(Any[S(), D(), S()]) == [S(), D()] && length(Set(Any[S(), D()])) == 2
# `Option` is a plain struct to the joins: v1.13.2's rules (`Missing` is kept beside a type, two structs share `Any`)
struct Plain{T}; x::T; end
for (O, o) in ((Option, Option(1.0)), (Plain, Plain(1.0)))
    @assert Base.promote_typejoin(O{Float64}, Missing) === Base.promote_typejoin(Missing, O{Float64}) === Union{Missing, O{Float64}}
    @assert typejoin(O{Float64}, Missing) === Any && typejoin(O{Float64}, O{Int}) === O
    @assert [o, missing] isa Vector{Union{Missing, O{Float64}}} && [missing, o] isa Vector{Union{Missing, O{Float64}}}
end
lit() = [S(), D()]
tern(c) = c ? S() : D()
@assert Base.infer_return_type(lit, ()) === Vector{Any}
@assert Base.infer_return_type(tern, (Bool,)) === Union{S,D}
println("n405_a_join_ends: OK")
