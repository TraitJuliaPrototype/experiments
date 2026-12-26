# project: TraitWorld
# Gate (E-1016, stage noread; traits §14; the rule of finding 1160): a package's check answers a call of Julia's function at an open value by a declaration, by a
# builtin's meaning or by the module's own code, never by what Julia's code says there. A call that none of these answers is refused at its line, and the message
# names the call and one thing to write; with it written the package passes.
# - at a variable's type; at a variable that is read at its trait's box (`x::T` alone, `T <: Equatable`), where Julia's code took the box for the value;
# - at an abstract type of the module's own, that others may add types and methods to;
# - one fault for one cause: what follows from a call that nothing answers is not said again.
#     julia --project=<TraitWorld> n395_julias_code_is_no_contract.jl
using Test, TraitWorld
const N = Ref(0)
said(t) = try
    include_string(Main, string("module M", N[] += 1, "\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n", t, "\nend")); ""
catch e
    while e isa LoadError; e = e.error; end
    sprint(showerror, e)
end
const ASSUME = "write `@assume` before the call with its result's type, `@assume f(x)::R`, or a function of your own that states it"
@testset "a call that nothing states is refused, and passes with what its message says" begin
    for (sig, call, name, R) in (("(v::Vector{T})::T where {T}", "rand(v)", "rand(::Vector{T})", "T"),
                                 ("(x::T, y::T)::T where {T}", "something(x, y)", "something(::T, ::T)", "T"),
                                 ("(x::T, i::Int)::Int where {T<:Base.Equatable}", "something(x, i)", "something(::<:Base.Equatable, ::Int64)", "Int"),
                                 ("(v::Vector{T})::Tuple{T,Int} where {T<:Comparable}", "findmax(v)", "findmax(::Vector{T})", "Tuple{T,Int}"))
        s = said("function f$sig\n    return $call\nend")
        @test occursin("f: undeclared: nothing states what `$name` returns", s) && occursin(ASSUME, s) && occursin("(string:6)", s)
        @test count("\n  f: ", s) == 1
        @test said("function f$sig\n    return @assume $call::$R\nend") == ""
    end
end
@testset "at a trait's box the value is some member" begin
    # `something(nothing, 2)` is 2: at `T = Nothing` the function's own result is no `T`
    @test occursin("undeclared", said("function f(x::T, y::Int)::T where {T<:Base.Equatable}\n    return something(x, y)\nend"))
    @test said("function f(x::T)::Bool where {T<:Base.Equatable}\n    return isnothing(x)\nend") == ""
end
@testset "at an abstract type of the module's own" begin
    s = said("abstract type Shape end\nstruct Square <: Shape; s::Float64; end\nconst LAST = Ref{Shape}(Square(0.0))\nfunction f(x::Float64)::String\n    LAST[] = Square(x)\n    return summary(LAST[])\nend")
    @test occursin("undeclared: nothing states what `summary(", s) && occursin(ASSUME, s)
end
println("n395_julias_code_is_no_contract: OK")
