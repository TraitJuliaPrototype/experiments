# Gate (compiler §5.2, §5.5; findings 477, 496; stage s475): dispatch, an insertion and compiled code give one answer. An
# insertion that makes a call ambiguous ends the answer the call had, in every kind of caller; a caller compiled at a trait
# finds the ambiguity that dispatch finds, also where a third method lies between the two; a trait's joining or leaving a
# trait reaches a caller that was compiled at a call without a method; and a match is hidden by no method that hides it
# through a type's membership alone, which can end.
#     julia --project=<TraitWorld> n227_one_order_everywhere.jl
# project: TraitWorld
using TraitWorld
fails = 0; row(n, ok) = (println(ok ? "PASS " : "FAIL ", n); ok || (global fails += 1); nothing)
why(e) = occursin("ambiguous", sprint(showerror, e)) ? :ambiguous : :none
@trait G227; @trait N227
struct GW; end; @implement G227 GW
struct NV; end; @implement N227 NV
struct BV; end; @implement G227 BV; @implement N227 BV
struct EM; end; @implement G227 EM
out(g, x...) = try Base.invokelatest(g, x...) catch e; e isa MethodError ? why(e) : rethrow() end
# the callers: at run time, at the value's type, at a wide type
macro callers(f); d, s, w = Symbol(f, :_d), Symbol(f, :_s), Symbol(f, :_w); esc(:(($d(r::Vector{Any}) = $f(r[1]); $s(x) = $f(x); $w(r::Ref{T}) where {T} = $f(r[])))); end
all4(f, x, T) = (fn(s) = getglobal(Main, Symbol(f, s)); a = (out(fn(:_d), Any[x]), out(fn(:_s), x), out(fn(:_w), Ref{T}(x)), out(f, x)); allequal(a) ? a[1] : a)
# 477: an insertion that makes a call ambiguous
i1(::N227) = 3; i1(::Union{N227,Int}) = 1; @callers i1
row("477, before", (all4(i1, BV(), N227), all4(i1, NV(), N227), all4(i1, 1, Any)) === (3, 3, 1))
i1(::G227) = 2
row("477, after", (all4(i1, BV(), N227), all4(i1, NV(), N227), all4(i1, GW(), G227)) === (:ambiguous, 3, 2))
# 496: a method between two that are not ordered
c1(::N227) = 3; c1(::G227) = 2; c1(::Union{Int,G227}) = 4; @callers c1
row("496", (all4(c1, BV(), G227), all4(c1, BV(), N227), all4(c1, GW(), G227), all4(c1, 1, Any)) === (:ambiguous, :ambiguous, 2, 4))
# a match hidden through a membership
h1(::G227) = 2; h1(::Union{G227,EM}) = 1; @callers h1
row("hidden, while a member", (all4(h1, EM(), G227), all4(h1, GW(), G227)) === (2, 2))
delete_membership(G227, EM)
row("hidden, after its end", (all4(h1, EM(), Any), all4(h1, GW(), G227), all4(h1, GW(), Any)) === (1, 2, 2))
# a trait joins a trait, and leaves it
j1(::G227) = 2; j1(::N227) = 3; @callers j1
row("two traits not ordered", all4(j1, BV(), G227) === :ambiguous)
@implement G227 N227
row("one joins the other", (all4(j1, BV(), G227), all4(j1, NV(), G227), all4(j1, GW(), G227)) === (3, 3, 2))
delete_membership(G227, N227)
row("and leaves it", (all4(j1, BV(), G227), all4(j1, NV(), N227), all4(j1, GW(), G227)) === (:ambiguous, 3, 2))
fails == 0 || (println("n227_one_order_everywhere: FAILED"); exit(1))
println("n227_one_order_everywhere: OK")
