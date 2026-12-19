# project: TraitWorld
# Gate (W-192 FT-A3 step (b), open issue 294's rule; traits §14, compiler §2.7, §3.4): `isfullytyped(report; session =
# true)` answers for a session: every call settled there, so nothing is dispatched when it runs. The report's session
# sites are the record's calls left to run time, by one rule with the code's bits. The program RT12b (E-596) calls an
# owner-only function `g`, whose methods take `Int` and `Float64`, at an element of a `Vector{Any}`: the lookup does not
# cover the call, and both matches are cases Julia's inliner tests, so the session compiles the two cases and Julia's
# `MethodError` in the rest (E-603) and dispatches nothing; a closed build resolves the call by the types counted at the
# place (a set by use, compiler §7.6). So RT12b is fully typed in a session too, and the report names no session site.
# The program RT12c calls `h` at such an element, where one match, `h(::Vector{T}) where T`, has a static parameter the
# call does not know: no case, so the session leaves the rest of the call to dispatch, and the report names `h(::Any)` a
# call left to run time, at its line, with its root cause.
using TraitWorld

module RT12b
using TraitWorld
@trait_module
g(x::Int) = x + 1
g(x::Float64) = x + 2.0
function main(args::Vector{String})
    v = Any[1, 2.0, "x"]
    s = 0.0
    for x in v
        x isa String && continue
        s += g(x)
    end
    return s
end
end

module RT12c
using TraitWorld
@trait_module
h(x::Int) = x + 1
h(x::Vector{T}) where {T} = length(x)
function main(args::Vector{String})
    v = Any[1, [1.0, 2.0]]
    s = 0
    for x in v
        s += h(x)
    end
    return s
end
end

@assert RT12b.main(String[]) == 6.0
r = fully_typed(RT12b.main, (Vector{String},))
@assert isfullytyped(r) "a closed build resolves g by the types counted at the place"
@assert isfullytyped(r; session = true) "the session compiles g's two cases and MethodError in the rest: $([s.call for s in r.session_sites])"
@assert isempty(r.session_sites)

@assert RT12c.main(String[]) == 4
r = fully_typed(RT12c.main, (Vector{String},))
@assert !isfullytyped(r; session = true) "a match with unknown static parameters leaves the rest to dispatch"
s = only(filter(s -> occursin("h(::Any)", s.call), vcat(r.session_sites, r.sites)))
hline = findfirst(l -> occursin("s += h(x)", l), readlines(@__FILE__))  # the call's line, read from this file, not pinned
@assert s.line == hline "the site is the call of h, at its line $hline: $(s.call) at $(s.line)"
@assert any(c -> occursin("an element of Vector{Any}", c), s.cause) "its root cause: an element of the Vector{Any} the loop iterates"
println("n110_session_sites: OK")
