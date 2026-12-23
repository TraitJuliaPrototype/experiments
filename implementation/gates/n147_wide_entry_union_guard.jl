# Gate (compiler §5.5; finding 368): the wide entry of an unspecialized method is guarded by every method that a call under
# it could take. Two methods meet by what could join a set; one hides another only where it covers it whatever joins. An
# Int takes `f(x::Union{X, Int})` beside `f(x::X)`, whatever was called before: with the set in a union, in a variable's
# bound, nested, in a vararg, in a keyword method, for type values, and with two sets in one vararg's union, which the
# intersection made one of the two (the type cache, asked in the could-join mode; compiler §4.9). And where the order of
# three methods runs in a circle: a method is not hidden by one that it is itself more specific than, at a call that
# dispatches and in a caller compiled at `Number`.
#     julia --project=<TraitWorld> n147_wide_entry_union_guard.jl
# project: TraitWorld
using TraitWorld, Test
@trait X147; @trait Y147
struct M147 end; @implement X147 M147
struct N147 end; @implement Y147 N147
run147(f, xs...; kw...) = [try Base.invokelatest(f, x; kw...) catch e; e isa MethodError ? :none : rethrow() end for x in xs]
f(x::Union{X147,Int}) = 4;                  f(@nospecialize(x::X147)) = 2;             f(@nospecialize(x)) = 3
b(x::T) where {T<:Union{X147,Int}} = 4;     b(@nospecialize(x::X147)) = 2;             b(@nospecialize(x)) = 3
n(x::Union{Vector{<:X147},Vector{Int}}) = 4; n(@nospecialize(x::Vector{<:X147})) = 2;  n(@nospecialize(x)) = 3
v(x::Union{X147,Int}...) = 4;               v(@nospecialize(x::X147)) = 2;             v(@nospecialize(x...)) = 3
k(x::Union{X147,Int}; q = 0) = 4;           k(@nospecialize(x::X147); q = 0) = 2;      k(@nospecialize(x); q = 0) = 3
t(x::Union{Type{<:X147},Type{Int}}) = 4;    t(@nospecialize(x::Type{<:X147})) = 2;     t(@nospecialize(x)) = 3
w(@nospecialize(x::Union{X147,Y147}...)) = 4; w(@nospecialize(x)) = 3
@test run147(f, "s", 1, M147(), 'c', 1) == [3, 4, 2, 3, 4]
@test run147(b, "s", 1, M147(), 'c', 1) == [3, 4, 2, 3, 4]
@test run147(n, "s", [1], [M147()], 'c', [1]) == [3, 4, 2, 3, 4]
@test run147(v, "s", 1, M147(), 'c', 1) == [3, 4, 2, 3, 4]
@test run147(k, "s", 1, M147(), 'c', 1; q = 1) == [3, 4, 2, 3, 4]
@test run147(t, String, Int, M147, Char, Int) == [3, 4, 2, 3, 4]
@test run147(w, "s", N147(), M147(), 'c', N147()) == [3, 4, 4, 3, 4]
@test Base.invokelatest(which, f, Tuple{Int}).sig == Tuple{typeof(f),Union{X147,Int}}
@trait S147 <: X147; struct K147 end; @implement S147 K147; @implement S147 Bool
o(@nospecialize(x::Number)) = 1; o(@nospecialize(x::Union{X147,Int})) = 2; o(@nospecialize(x::S147)) = 3
oc(r::Base.RefValue{Number}) = o(r[])
@test run147(o, 1.0, 1, M147(), K147()) == [1, 2, 2, 3]
@test run147(oc, Ref{Number}(1.0), Ref{Number}(1)) == [1, 2]
println("n147_wide_entry_union_guard: OK")
