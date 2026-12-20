# w316-review (E-680): calls at a failed member whose method cache entry is made at a signature wider than the call's
# types (a vararg, a `@nospecialize` argument at the set): after the check fails, does dispatch still serve the call
# from that entry? `julia widened.jl <way>`, each way in a process of its own; the rule: ImplementError.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
va(xs::Grow...) = gsz(xs[1])
vafw(n) = va(FW(n), GW(n))                                   # the failed member first
vagw(n) = va(GW(n), FW(n))                                   # the failed member second: its result unused
nsp(@nospecialize(x::Grow)) = gsz(x)
nspw(n) = nsp(FW(n))                                         # a @nospecialize argument at the set
va1(xs::Grow...) = gsz(xs[1])
va1w(n) = va1(FW(n))                                         # a vararg, one argument
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 90) end
answer(T) = let r = get(TraitWorld._CHECKED, (T, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
flat(c) = first(replace(string(c), '\n' => ' ', r"\s+" => ' '), 300)
const WAYS = (; vafw, vagw, nspw, va1w)
w = Symbol(ARGS[1]); f = WAYS[w]
println("widened: ", w, ": inferred ", Base.return_types(f, (Int,))[1], "; (3): ", run1(f, 3), "; again: ", run1(f, 3),
        "; the answer at FW{Int64}: ", answer(FW{Int64}), "; typed ", flat(code_typed(f, (Int,))[1]))
m = only(methods(w === :nspw ? nsp : w === :va1w ? va1 : va))
println("widened: ", w, ": specializations ", join(string.([mi.specTypes for mi in Base.specializations(m)]), ", "))
