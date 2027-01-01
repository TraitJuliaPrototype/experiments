# project: TraitWorld
# Gate (E-1016, stage noread; traits §14; the rule of finding 1160): a package's check answers a call of Julia's function at an open value by a declaration, by a
# builtin's meaning or by the module's own code, never by what Julia's code says there. A call that none of these answers is refused at its line, and the message
# names the call and one thing to write; with it written the package passes.
# - at a variable's type; at a variable that is read at its trait's box (`x::T` alone, `T <: Equatable`), where Julia's code took the box for the value;
# - at an abstract type of the module's own, that others may add types and methods to;
# - what an `@assume` says holds at run time: a later package's method that returns something else raises at the package's line;
# - another package's undeclared function at an abstract type is refused as Julia's is, and its declared one at a value of a trait is answered by the declaration;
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
    for (sig, call, name, R) in (("(x::T, y::T)::T where {T}", "rand((x, y))", "rand(::Tuple{T, T})", "T"),
                                 ("(x::T, y::T)::T where {T}", "something(x, y)", "something(::T, ::T)", "T"),
                                 ("(x::T, i::Int)::Int where {T<:Base.Equatable}", "something(x, i)", "something(::T, ::Int64)", "Int"),
                                 ("(v::Vector{T})::Int where {T<:Comparable}", "partialsortperm(v, 1)", "partialsortperm(::Vector{T}, ::Int64)", "Int"))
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
@testset "an assumption is asked at run time" begin
    M = N[] + 1
    @test said("function f(v::Vector{T})::Vector{T} where {T}\n    return @assume circshift!(v, 1)::Vector{T}\nend") == ""
    f = Base.invokelatest(getglobal, getglobal(Main, Symbol("M", M)), :f)
    @test Base.invokelatest(f, [1, 2]) == [2, 1]
    @eval struct Cell; x::Int; end
    @eval Base.circshift!(v::Vector{Cell}, n::Integer) = nothing
    @test_throws TraitWorld.AssumptionError Base.invokelatest(f, [Base.invokelatest(Cell, 1)])
end
@testset "another package's undeclared function at an abstract type" begin
    @eval module PM; export measure, Shape, Square; abstract type Shape end; struct Square <: Shape end; measure(x::Shape) = 1.0; end
    s = said("using Main.PM\nconst L = Ref{Shape}(Square())\nfunction f(x::Float64)::Float64\n    return measure(L[])\nend")
    @test occursin("undeclared", s) && occursin("measure", s)
end
@testset "another package's declared function at a value of a trait is its declaration" begin
    # (with a keyword Julia puts the body in a method of a hidden function, which nothing declares)
    @eval module PK; using TraitWorld; @enforce_fully_typed @trait_module; export Sized, room, grown; @trait Sized begin; room(x::Sized)::Int; end
        @implement Sized Int begin; room(x) = x; end; grown(x::Sized; by::Int = 1)::Int = room(x) + by; end
    for call in ("grown(x)", "grown(x; by = n)", "n === nothing ? grown(x) : grown(x; by = n)")
        @test said("using Main.PK\nfunction f(x::T, n::$(occursin("nothing", call) ? "Union{Int, Nothing}" : "Int"))::Int where {T <: Sized}\n    return $call\nend") == ""
    end
    @test occursin("a keyword outside its declared type", said("using Main.PK\nfunction f(x::Sized)::Int\n    return grown(x; by = \"a\")\nend"))
    @test occursin("nothing states what `grown(::T; by::String)` returns", said("using Main.PK\nfunction f(x::T)::Int where {T <: Sized}\n    return grown(x; by = \"a\")\nend"))
end
@testset "what follows from a result nobody states is not said again" begin
    s = said("function f(v::Vector{T})::Int where {T}\n    return length(collect(enumerate(diff(v))))\nend")
    @test occursin("undeclared: nothing states what `diff(", s) && !occursin("not yet", s) && count("(string:", s) == 1
end
println("n395_julias_code_is_no_contract: OK")
