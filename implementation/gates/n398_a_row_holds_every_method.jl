# project: TraitWorld
# Gate (E-1016, stage noread; traits §14; the rule of finding 1160): what a package's check knows of an order's function is what Base's row states of it, and what
# the function asks of the values. (On julia 6ae09a5637 with TraitWorld 4a29fc0 the first and the third fail: no row, and no question where another package has a method.)
# - another package's method is held to the row: a `maximum` or `max` of one's own type that states nothing is refused in a fully typed package;
# - the operation is asked whoever has a method: where a package has a `max` of its own, `max(x, y)` at a type of no order is refused still;
# - `clamp` compares by `<`, which `Comparable` does not state; the message says which bound does. So does the one of a test that returns no `Bool`;
# - an interpolation with text in it is a `String`, whatever is written; `string(x, y)` of any two values is some string.
#     julia --project=<TraitWorld> n398_a_row_holds_every_method.jl
using Test, TraitWorld
const N = Ref(0)
said(t) = try
    include_string(Main, string("module M", N[] += 1, "\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n", t, "\nend")); ""
catch e
    while e isa LoadError; e = e.error; end
    sprint(showerror, e)
end
const OWN = "struct P; a::Float64; end\nBase.isless(p::P, q::P)::Bool = p.a < q.a\n@implement Comparable P\nf(p::P)::Float64 = p.a\n"
@testset "a method is held to the row: $m" for (m, name) in (("Base.maximum(v::Vector{P}) = Any[1][1]", "maximum"), ("Base.max(p::P, q::P) = Any[1][1]", "max"), ("Base.isnothing(p::P)::String = \"no\"", "isnothing"),
                                                            ("Base.sort(v::Vector{P})::Int = 1", "sort"), ("Base.:(==)(p::P)::String = \"no\"", "=="))
    s = said(OWN * m)
    @test occursin(string(name, ": result: returns"), s)
end
@testset "the order is asked whoever has a method" begin
    @eval module D; struct Dual; a::Float64; end; Base.max(p::Dual, q::Dual) = p; Base.maximum(v::Vector{Dual}) = v[1]; end
    for (sig, call) in (("(x::T)::T", "max(x, x)"), ("(v::Vector{T})::T", "maximum(v)"), ("(x::T)::Int", "cmp(x, x)"))
        s = said("function f$sig where {T}\n    return $call\nend")
        @test occursin("isless", s) && occursin("(a bound by `Comparable` states it)", s)
        @test said("function f$sig where {T<:Comparable}\n    return $call\nend") == ""
    end
end
@testset "a refusal names the bound that states it" begin
    for call in ("clamp(x, x, x)", "x < x ? x : x")
        s = said("function f(x::T)::T where {T<:Comparable}\n    return $call\nend")
        @test occursin("nothing states what `<(::T, ::T)` returns (a bound by `FloatLike` or `IntegerLike` states it; `Comparable`'s order is `isless`)", s)
        @test said("function f(x::T)::T where {T<:FloatLike}\n    return $call\nend") == ""
    end
    for call in ("count(==(x), v)", "something(findfirst(==(x), v), 0)")
        s = said("function f(x::T, v::Vector{T})::Int where {T<:Comparable}\n    return $call\nend")
        @test occursin("returns `Bool` or `missing`; `==` returns a `Bool` at a type bounded by `Base.Equatable`, `isequal` at any", s)
        @test said("function f(x::T, v::Vector{T})::Int where {T<:Base.Equatable}\n    return $call\nend") == ""
    end
end
@testset "text" begin
    for call in ("\"x = \$x\"", "\"\$(x)!\"", "\"\$x\$x\"", "string(x)", "lpad(string(x), 8)", "join([x, x], \", \")")
        @test said("function f(x::T)::String where {T}\n    return $call\nend") == ""
    end
end
println("n398_a_row_holds_every_method: OK")
