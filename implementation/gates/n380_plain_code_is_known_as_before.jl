# Gate (E-1013; ../opt/): Base's `Option` takes nothing from what Julia knows of code that uses none. `==`, `!=`, `isequal` and `ismissing` beside an `Any` have the results they had, and no
# method of `==`, `<` or `<=` takes an `Option` beside any other value: such a method would match each of these calls. (`<` and `<=` at an `Any` may meet an `Option`, so there an `Option{Bool}` is a result.)
#     julia n380_plain_code_is_known_as_before.jl
using Test
using Base: Option
struct Apart; x::Int; end
# what a caller knows of the call: the methods in the order of dispatch, as inference reads a call (`infer_return_type(f, T)` itself joins every method that meets `T`)
known(f, T...) = Base.infer_return_type((x...) -> f(x...), Tuple{T...})
@testset "plain code is known as before" begin
    U = Union{Bool, Missing}
    for T in (Module, Apart, Core.MethodInstance, typeof(sin))
        @test known(==, T, Any) == known(==, Any, T) == known(!=, T, Any) == U && known(isequal, T, Any) == known(isequal, Any, T) == Bool
        @test known(==, T, Int) == known(==, Int, T) == Bool
        @test known(<, T, Any) <: Union{U, Option{Bool}}
    end
    @test known(ismissing, Any) == Bool && known(<, Int, Int) == known(==, Int, Float64) == Bool
    f(x) = ismissing(x) ? 0.0 : x                                        # a test still says what is left
    @test known(f, Union{Missing,Float64}) == Float64 && known(f, Union{Missing,Int,Nothing}) == Union{Float64,Int,Nothing}
    g(v) = (s = 0.0; for x in v; ismissing(x) || (s += x); end; s)
    @test known(g, Vector{Union{Missing,Float64}}) == Float64
    for f in (==, <, <=)
        ours = [m for m in methods(f) if any(p -> p isa Type && p !== Any && (Base.unwrap_unionall(p) isa DataType) && p <: Option && p !== Union{}, Base.unwrap_unionall(m.sig).parameters[2:end])]
        @test all(m -> all(p -> p <: Union{Option,Missing}, Base.unwrap_unionall(m.sig).parameters[2:end]), ours)
    end
    # an `==` of two values nothing compares is still the instruction it was
    same(a::Apart, b::Module) = a == b
    ir = only(code_typed(same, Tuple{Apart, Module}))[1]
    @test length(ir.code) <= 2 && !any(x -> x isa Expr && x.head in (:call, :invoke) && !(x.args[1] === GlobalRef(Core, :(===))), ir.code)
end
println("n380_plain_code_is_known_as_before: OK")
