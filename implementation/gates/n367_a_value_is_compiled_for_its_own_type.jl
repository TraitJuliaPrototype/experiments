# n367 (finding 1100; stage own; traits §7, §9): a value is compiled for its own type unless someone writes that it is dynamic. A library writes it at its entry, `default_dynamic(X, m)`: a plain
# member becomes the box, a value of `compiled_for` and a box come back as they are, by dispatch. No annotation changes what a method is compiled for: a function at `f::Callable{A, S}` is taken
# as it is, and its signature is checked where it enters, once.
# project: TraitWorld
using Test, TraitWorld
@trait Model begin
    rate(m::Model, x::Float64)::Float64
end
@trait Named begin
    label(m::Named)::String
end
struct M1; k::Float64; end; rate(m::M1, x::Float64)::Float64 = m.k * x; label(::M1)::String = "m1"
@implement Model M1; @implement Named M1
@trait Col{T} begin
    at(c::Col{T}, i::Int)::T
end
struct C1{T}; v::Vector{T}; end; (at(c::C1{T}, i::Int)::T) where {T} = c.v[i]
@implement Col{T} C1{T} where {T}
const F = Callable{Tuple{Float64}, Float64}
specs(f) = Any[s.specTypes for m in methods(f) for s in Base.specializations(m) if s !== nothing]
compiled_at(f, T) = any(s -> any(p -> p === T, Base.unwrap_unionall(s).parameters), specs(f))

@testset "default_dynamic: a plain member, the caller's choice, a box" begin
    m = M1(2.0)
    @test default_dynamic(Model, m) isa Dynamic{Model}
    w = compiled_for(m); @test default_dynamic(Model, w) === w
    d = Dynamic{Model}(m); @test default_dynamic(Model, d) === d
    @test Dynamic{Model}(w) isa Dynamic{Model}                                    # (`Dynamic{X}(m)` boxes every value)
    @test default_dynamic(All{Model, Named}, m) isa Dynamic{All{Model, Named}}
    @test default_dynamic(Col{Int}, C1([1, 2])) isa Dynamic{Col{Int}}
    @test_throws Exception default_dynamic(Col, C1([1, 2]))
    @test_throws Exception default_dynamic(Model, "no member")
    f = x -> 2x
    @test default_dynamic(F, f) isa Dynamic{F}
    @test_throws MethodError default_dynamic(F, (x, y) -> x)
    @test_throws MethodError default_dynamic(F, compiled_for((x, y) -> x))
    for v in (m, w, d)                                                             # chosen by dispatch: nothing is left of the choice where the type is known
        rt = only(Base.return_types(x -> default_dynamic(Model, x), Tuple{typeof(v)})); @test isconcretetype(rt)
    end
    # (the function's own: a method on a type of somebody else's is refused in strict mode as a pirate's)
    @test TraitWorld.CC.is_owner_only(typeof(default_dynamic))
end

inner(m::Model, x::Float64)::Float64 = rate(m, x)
entry(m::Model, x::Float64)::Float64 = inner(default_dynamic(Model, m), x)
kwentry(x::Float64; m::Model)::Float64 = kwinner(x; m = default_dynamic(Model, m)); kwinner(x::Float64; m::Model)::Float64 = rate(m, x)
many(x::Float64, ms::Model...)::Float64 = manyinner(x, map(m -> default_dynamic(Model, m), ms)...); manyinner(x::Float64, ms::Model...)::Float64 = sum(m -> rate(m, x), ms)
@testset "a library's entry: inner code compiled once, and for the type where the caller asks" begin
    @test entry(M1(2.0), 3.0) == 6.0 && !compiled_at(inner, M1) && compiled_at(inner, Dynamic{Model})
    @test entry(compiled_for(M1(2.0)), 3.0) == 6.0 && compiled_at(inner, Compiled{M1})
    @test kwentry(3.0; m = M1(2.0)) == 6.0 && many(3.0, M1(1.0), M1(2.0)) == 9.0
    @test inner(M1(2.0), 3.0) == 6.0 && compiled_at(inner, M1)                   # (without it the value is compiled for its own type)
end

app(f::F, x::Float64)::Float64 = f(x)
eff(f::Callable{Tuple{Float64}, Nothing}, x::Float64)::Nothing = f(x)
struct M3 <: Function; n::Ref{Int}; end; rate(m::M3, x::Float64)::Float64 = 2x; (m::M3)(x::Float64) = (m.n[] += 1); @implement Model M3
both(m::All{Model, Callable{Tuple{Float64}, Nothing}}, x::Float64) = (m(x); m.n[] == 1 ? rate(m, x) : 0.0)
par(f::Callable{Tuple{T}, T}, v::Vector{T}) where {T} = f(v[1])
free(f::Callable{Tuple{T}, S}, v::Vector{T}) where {T, S} = f(v[1])
@testset "a function at Callable is taken as it is, and checked where it enters" begin
    g = x -> 3x; @test app(g, 2.0) == 6.0 && compiled_at(app, typeof(g)) && !compiled_at(app, Dynamic{F})
    @test_throws MethodError app((x, y) -> x, 1.0)
    @test_throws TypeError app(x -> "text", 1.0)                                  # (its result as inferred is outside `S`)
    @test app(Dynamic{F}(g), 2.0) == 6.0 && app(compiled_for(g), 2.0) == 6.0
    n = Ref(0); @test eff(x -> (n[] += 1), 1.0) === nothing && n[] == 1            # (called for its effect)
    @test both(M3(Ref(0)), 1.0) == 2.0                                            # (a `Model` too: it enters as itself, no function that drops its result)
    @test par(x -> x + 1, [1, 2]) == 2; @test_throws TypeError par(x -> "a", [1]); @test_throws MethodError par((x, y) -> x, [1])
    @test free(x -> "a", [1]) == "a"                                               # (`S` is bound by nothing: not asked)
    # nothing is left of the check where the function's type is known
    ci = only(code_typed(app, Tuple{typeof(sin), Float64}))[1]
    @test !any(s -> Meta.isexpr(s, :call) && occursin("hasmethod", string(s)), ci.code)
end
println("n367_a_value_is_compiled_for_its_own_type: OK")
# a package's check at a function known by its trait only (read from a field), kept at its own type in a struct whose bound asks for the signature
@testset "a function called for its effect, known by its trait only, passes the check where it is kept" begin
    @eval module Keeps
        using TraitWorld
        @enforce_fully_typed @trait_module
        export enter
        struct Keep{C <: Callable{Tuple{Float64}, Nothing}}; f::C; end
        Keep(c::Callable{Tuple{Float64}, Nothing}) = Keep{typeof(c)}(c)
        struct Raw; f::Callable; end
        run(k::Keep, x::Float64)::Nothing = k.f(x)
        enter(f::Callable{Tuple{Float64}, Nothing}, x::Float64)::Nothing = (r = Raw(f); run(Keep(r.f::Callable{Tuple{Float64}, Nothing}), x))
    end
    n = Ref(0); @test Base.invokelatest(Keeps.enter, x -> (n[] += 1), 1.0) === nothing && n[] == 1
end
