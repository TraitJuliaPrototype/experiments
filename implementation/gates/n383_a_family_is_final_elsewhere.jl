# project: TraitWorld
# Gate (E-1013; compiler §4.8): a family whose membership rests on its parameter's (`Fam{T} where {T <: P}` in `P`, as `Base.Option` in `Equatable`) is no final non-member of `P`, nor of a set that `P` is in.
# Of any other set it is a final one: `x isa Q` folds, with an edge, so what is compiled for the family's columns holds no branch for a trait they have not joined. Until this stage it folded at no set.
# Each answer is asked again after the memberships that change it: of the parameter, of the family, of the one set in the other.
#     julia --project=<TraitWorld> n383_a_family_is_final_elsewhere.jl
using Test, TraitWorld
@trait P383
@trait Q383
@trait R383
struct Fam{T}; x::T; end
struct A383; end
struct B383; end
struct C383; end
@implement P383 Fam{T} where {T <: P383}
known(f, T) = Base.infer_return_type(f, Tuple{T})
@testset "a family is final elsewhere" begin
    inp(x) = x isa P383 ? 1 : "a"
    inq(x) = x isa Q383 ? 1 : "a"
    inr(x) = x isa R383 ? 1 : "a"
    fl(x) = x isa Base.Floatable ? 1 : "a"
    a, b, c = Fam(A383()), Fam(B383()), Fam(C383())
    @test inp(a) == inq(a) == inq(b) == inq(c) == inr(a) == inr(c) == "a"
    @test known(inq, typeof(a)) == known(inr, typeof(a)) == known(fl, Base.Option{String}) == known(fl, Base.Option{Float64}) == String
    @test known(inp, typeof(a)) == Union{Int,String}                    # its parameter may join `P`
    @implement P383 A383
    @test inp(a) == 1 && inq(a) == "a"
    @implement Q383 P383                                                # one set in the other: the family's members of `P` are in `Q` now
    @test inq(a) == 1 && inq(b) == "a" && inr(a) == "a"
    @test known(x -> x isa Q383 ? 1 : "a", typeof(b)) == Union{Int,String} && known(inr, typeof(b)) == String
    @implement P383 B383                                                # and one that joins `P` later
    @test inp(b) == inq(b) == 1 && inr(b) == "a" && inq(c) == "a"
    @implement R383 Fam{T} where {T}
    @test inr(a) == inr(b) == inr(c) == 1 && inq(c) == "a"
    @implement P383 C383
    @test inp(c) == inq(c) == inr(c) == 1
end
println("n383_a_family_is_final_elsewhere: OK")
