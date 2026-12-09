using TraitWorld, Test
# A recursion cycle through plain code: the plain member passes a value typed `Any` to a method with one method that
# specializes, a call only the optimizer leaves to dispatch. The check raises and the report names it (traits §14,
# T-100's cycle part).
module CyclePlain71
const P = parentmodule(@__MODULE__)
@noinline hh(x) = x
g(v::Vector{Any}, n::Int) = n <= 0 ? 0 : hh(v[1])::Int + P.CycleTyped71.f(v, n - 1)
end
module CycleTyped71
using TraitWorld
import ..CyclePlain71
@enforce_fully_typed f(v::Vector{Any}, n::Int) = n <= 0 ? 0 : CyclePlain71.g(v, n - 1)
end
@testset "a recursion cycle through plain code" begin
    @test_throws TraitWorld.NotFullyTypedError CycleTyped71.f(Any[1], 3)
    @test !isfullytyped(fully_typed(CycleTyped71.f, (Vector{Any}, Int)))
end
