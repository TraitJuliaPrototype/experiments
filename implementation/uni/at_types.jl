# The other rule (E-1012): an entry read again at the types its caller has, `Vector{Union{Missing,Float64}}` as it is. Two parts, both in the library:
#   - the engine at those types (`check_bounds(…; at)`), and what it calls of checked packages at a union inside a type, each at its call's types: it
#     refuses a call that has no method for one arm of a union;
#   - what a build says of the call (`ask_build`), a call that no method takes counted at Julia's types too: it reads Julia's own code.
module AtTypes
using TraitWorld
const TW = TraitWorld; const B = TW.Bounds
inside(T) = T isa Union ? inside(T.a) || inside(T.b) : T isa UnionAll ? inside(Base.unwrap_unionall(T)) : T isa DataType && T.name !== Tuple.name && any(p -> p isa Union || p isa Type && inside(p), T.parameters)
"`(verdict, fault, method)` of the engine at `sig`, and at the calls at a union it makes."
function engine(m::Method, sig; seconds = 12)
    seen = Set{Any}(); work = Any[(m, sig)]
    while !isempty(work)
        (x, s) = popfirst!(work); (x, s) in seen && continue; push!(seen, (x, s))
        v = only(B.check_bounds(x.module; ms = Method[x], root = TW._package_root(x.module), at = TW.CheckSignature(x, s, B.check_signatures_of(x)[1].vars, B.check_signatures_of(x)[1].unhandled), builds = false).verdicts)
        v.verdict === :pass || return v.verdict, (isempty(v.faults) ? nothing : first(v.faults)), x
        for r in v.record
            any(inside, (Base.unwrap_unionall(r.sig)::DataType).parameters[2:end]) || continue
            ms = Base._methods_by_ftype(r.sig, -1, Base.get_world_counter())
            for mm in something(ms, ()); y = mm.method; B.is_julias(y.module) || B.of_library(y) || TW._is_trait_method(y) || B.implicit_ctor(y) || push!(work, (y, r.sig)); end
        end
    end
    return :pass, nothing, m
end
"What a build says: `(state, why)`, `state` one of `builds`, `fails`, `lacks`."
function build(sig)
    A = B.Asking(Base.get_world_counter(), TW._build_base()); a = try B.ask_build(A, sig) finally B.end_asking!(A) end
    a.state === :fails && return :fails, string(a.why)
    return isempty(a.none) ? (:builds, "") : (:lacks, join(unique([string(B.CallText(x[1]), " [", x[2], "]") for x in a.none]), "; "))
end
end
