# w336-review (E-694): a call at a failed member first compiled inside another function's inference (the review's
# variants.jl `nspalt` returned 1.5), against the same call first compiled at top level. `julia nested.jl <way>`, each
# way in a process of its own, with JULIA_MEMBER_CHECKS_REPORT=2. The rule: the member's ImplementError.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
nsp(@nospecialize(x::Grow)) = gsz(x)
nspf(n) = nsp(FW(n))                         # a @nospecialize argument at the set
ps(x::Grow) = gsz(x)
psf(n) = ps(FW(n))                           # a method at the set
vecel(v::Vector{<:Grow}) = gsz(v[1])
vecw(n) = vecel([FW(n)])                     # a type parameter
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 60) end
wnsp(n) = run1(nspf, n)                      # each first compiled inside another function
wps(n) = run1(psf, n)
wvec(n) = run1(vecw, n)
flat(c) = first(replace(string(c), '\n' => ' ', r"\s+" => ' '), 300)
answer(T) = let r = get(TraitWorld._CHECKED, (T, Grow), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
const WAYS = (; wnsp, wps, wvec)
w = Symbol(ARGS[1])
r = w in (:nspf, :psf, :vecw) ? run1(getfield(Main, w), 3) : WAYS[w](3)
r2 = w in (:nspf, :psf, :vecw) ? run1(getfield(Main, w), 3) : WAYS[w](3)
inner = w in (:wnsp, :nspf) ? nspf : w in (:wps, :psf) ? psf : vecw
println("nested: ", w, ": ", r, "; again: ", r2, "; FW: ", answer(FW{Int64}), "; ", nameof(inner), " typed ", flat(code_typed(inner, (Int,))[1]))
