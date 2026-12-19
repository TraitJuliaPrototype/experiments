# project: TraitWorld
# Gate (W-192 FT-A3 step (b); traits §14, T-202): `isfullytyped(report; session = true)` answers for a session: every
# call settled there, so nothing is dispatched when it runs. The program RT12b (E-596) calls an owner-only function `g`,
# whose methods take `Int` and `Float64`, at an element of a `Vector{Any}`: a closed build resolves it by the types
# counted at the place (a set by use, compiler §7.6). The report's session sites are the record's calls left to run time
# (compiler §3.4), by one rule with the code's bits, and compiler §2.7's rule counts a lookup that does not cover its call
# as left to dispatch for the rest (T-202, retired). The session's code does not dispatch here: it compiles `g`'s two
# methods as cases and Julia's `MethodError` in the rest (E-603). So the gate asserts the rule's count, which open issue
# 294 corrects: a lookup whose every match is a case is settled for its cases; with it the gate asserts
# `isfullytyped(r; session = true)`.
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

@assert RT12b.main(String[]) == 6.0
r = fully_typed(RT12b.main, (Vector{String},))
@assert isfullytyped(r) "a closed build resolves g by the types counted at the place"
@assert !isfullytyped(r; session = true) "the rule counts g(::Any) as left to dispatch (open issue 294)"
s = only(r.session_sites)
gline = findfirst(l -> occursin("s += g(x)", l), readlines(@__FILE__))  # the call's line, read from this file, not pinned
@assert occursin("g(::Any)", s.call) && s.line == gline "the site is the call of g, at its line $gline: $(s.call) at $(s.line)"
@assert any(c -> occursin("an element of Vector{Any}", c), s.cause) "its root cause: an element of the Vector{Any} the loop iterates"
println("n110_session_sites: OK")
