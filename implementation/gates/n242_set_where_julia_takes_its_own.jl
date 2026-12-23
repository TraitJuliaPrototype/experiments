# project: TraitWorld
# Gate (findings 572, 574; stage t561; compiler §4.8): a value known only by a set, where Julia takes a type of its own (a condition, an index, a name, an
# order, a type value, the step of an iteration). Inference found that no member of today is of that type, ended the code there and recorded nothing: after
# `@implement Q Bool` the test passed and the process crashed. The compiler's `hasintersect` now says "no" only where no membership could change it.
# On 21a661647d the process ends with signal 4 in the first row.
#     julia --project=<TraitWorld tree> n242_set_where_julia_takes_its_own.jl
using TraitWorld, Test
const MEM = Core.memoryrefnew(Memory{Int}([7, 8, 9])); gx = 5; g1(x) = 10
struct S2; a::Int; b::Int; end; mutable struct M2; a::Int; end
const ROWS = [
    ("r -> r.q ? 1 : 2", true, Bool, 1), ("r -> (n = 0; while r.q; n += 1; n > 2 && break; end; n)", true, Bool, 3), ("r -> Core.ifelse(r.q, 1, 2)", true, Bool, 1),
    ("r -> any(Q[r.q])", true, Bool, true), ("r -> isdefined(Main, r.q)", :gx, Symbol, true), ("r -> getglobal(Main, r.q)", :gx, Symbol, 5),
    ("r -> getfield((1, 2), r.q)", 2, Int, 2), ("r -> getfield(S2(1, 2), r.q)", 2, Int, 2), ("r -> getfield(S2(1, 2), r.q)", :b, Symbol, 2),
    ("r -> getfield((a = 1, b = 2), r.q)", :b, Symbol, 2), ("r -> (m = M2(3); setfield!(m, r.q, 4); m.a)", :a, Symbol, 4), ("r -> getfield(M2(3), :a, r.q)", :not_atomic, Symbol, 3),
    ("r -> fieldtype(S2, r.q)", :a, Symbol, Int), ("r -> fieldtype(r.q, 1)", S2, Type{S2}, Int), ("r -> isa(1, r.q)", Int, Type{Int}, true), ("r -> Int <: r.q", Int, Type{Int}, true),
    ("r -> Union{r.q,String}", Int, Type{Int}, Union{Int,String}), ("r -> (r.q, 1) isa Tuple{Q,Int}", Int, Type{Int}, false),
    ("r -> length(Core.memorynew(Memory{Int}, r.q))", 3, Int, 3), ("r -> Core.memoryrefget(MEM, r.q, true)", :not_atomic, Symbol, 7),
    ("r -> invoke(g1, r.q, 1)", which(g1, (Any,)), Method, 10), ("r -> ccall(r.q, Csize_t, (Cstring,), \"abc\")", cglobal(:strlen), Ptr{Nothing}, 0x3),
    ("r -> tuple(It(r.q)...)", nothing, Nothing, ()), ("r -> tuple(It(r.q)...)", (3, 2), Tuple{Int,Int}, (3,)), ("r -> tuple(0, It(r.q)...)", (3, 2), Tuple{Int,Int}, (0, 3))]
@testset "$code, $T" for (code, v, T, want) in ROWS
    M = Core.eval(Main, :(module $(gensym(:M)); using TraitWorld; import Main: MEM, S2, M2, g1; @trait Q; struct A; end; @implement Q A; struct R; q::Q; end
        struct It; q::Q; end; Base.iterate(x::It) = x.q; Base.iterate(::It, s) = nothing; end))
    code = replace(code, "MEM" => "Main.MEM"); a = Base.invokelatest(M.R, Base.invokelatest(M.A))
    old = include_string(M, code); try Base.invokelatest(old, a) catch end; try Base.invokelatest(old, a) catch end
    Core.eval(M, :(@implement Q $T)); r = Base.invokelatest(M.R, v)
    @test isequal(Base.invokelatest(old, r), want)                          # compiled before the declaration
    @test isequal(Base.invokelatest(include_string(M, code), r), want)      # and after it
end
println("n242: OK")
