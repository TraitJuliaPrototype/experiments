# project: TraitWorld
# Gate (E-1013, finding 1150; traits §10.4): a family joins `Equatable` where its parameter is a member, `@implement Base.Equatable S{T} where {T <: Base.Equatable}`: each member is checked at its first
# use, the family itself has nothing to check. Overflowed the stack on TraitWorld 4a29fc0. A member whose `==` gives no `Bool` is refused at that use; `Base.Option` joins so in Base.
#     julia --project=<TraitWorld> n382_a_family_joins_equatable.jl
using Test, TraitWorld
struct A1{T}; x::T; end
struct A2{T}; x::T; end
struct A3{T}; x::T; end
struct Odd{T}; x::T; end
Base.:(==)(a::A1, b::A1) = (a.x == b.x)::Bool
Base.:(==)(a::A2{T}, b::A2{T}) where {T} = (a.x == b.x)::Bool
Base.:(==)(a::A3{T}, b::A3{T}) where {T <: Base.Equatable} = (a.x == b.x)::Bool
Base.:(==)(a::Odd, b::Odd) = "neither"
const E = Base.Equatable
@testset "a family joins Equatable" begin
    for S in (:A1, :A2, :A3)
        @eval @implement Base.Equatable $S{T} where {T <: Base.Equatable}
        @test @eval $S{Float64} <: E && !($S{Vector{Int}} <: E) && $S{$S{Int}} <: E
    end
    @test_throws "outside Bool" @eval begin
        @implement Base.Equatable Odd{T} where {T <: Base.Equatable}
        same(a::T, b::T) where {T <: Base.Equatable} = a == b
        same(Odd(1), Odd(1))
    end
    @test Option{Float64} <: E && Option{Option{Int}} <: E && !(Option{Vector{Int}} <: E) && Option{String} <: Base.Comparable && !(Option{Complex{Int}} <: Base.Comparable)
end
println("n382_a_family_joins_equatable: OK")
