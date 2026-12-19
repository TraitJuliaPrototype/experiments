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
# call left to run time, at its line, with its root cause. The program RA is RT12b with `@noinline g(::Integer)`,
# `g(::AbstractFloat)`: matches at abstract signatures the session does not inline, which have no instance to invoke
# (`compileable_specialization`), so the session's code dispatches the call and the report names `g(::Any)`. The program
# RV calls `@noinline g(::Integer)` at an element of a `Vector{Integer}`: one covering match at an abstract signature,
# the same, so the report names `g(::Integer)`.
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

module RA
using TraitWorld
@trait_module
@noinline g(x::Integer) = x + 1
@noinline g(x::AbstractFloat) = x + 2.0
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

module RV
using TraitWorld
@trait_module
@noinline g(x::Integer) = x + 1
function main(args::Vector{String})
    v = Integer[1, 2]
    s = 0
    for x in v
        s += g(x)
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
# a session site at the line of the call `call` in module `M`'s main, read from this file
function site_of(r, call, linetext, modname)
    ss = filter(s -> occursin(call, s.call), vcat(r.session_sites, r.sites))
    length(ss) == 1 || error("$modname: one site $call expected, got $([s.call for s in vcat(r.session_sites, r.sites)])")
    lines = readlines(@__FILE__)
    start = findfirst(l -> l == "module $modname", lines)
    want = start + findfirst(l -> occursin(linetext, l), lines[start+1:end])
    only(ss).line == want || error("$modname: the site is at line $(only(ss).line), the call at $want")
    return only(ss)
end
@assert RA.main(String[]) == 6.0
r = fully_typed(RA.main, (Vector{String},))
@assert !isfullytyped(r; session = true) "abstract matches the session does not inline: the call is dispatched"
site_of(r, "g(::Any)", "s += g(x)", "RA")
@assert RV.main(String[]) == 5
r = fully_typed(RV.main, (Vector{String},))
@assert !isfullytyped(r; session = true) "a covering match at an abstract signature not inlined: the call is dispatched"
site_of(r, "g(::Integer)", "s += g(x)", "RV")
println("n110_session_sites: OK")
