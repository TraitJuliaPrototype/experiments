# project: TraitWorld
# Gate (W-192 FT-A3 step (b); traits §14, T-202): `isfullytyped(report; session = true)` answers for a session: every
# call settled there, so nothing is dispatched when it runs. The program RT12b (E-596) calls an owner-only function `g`,
# whose methods take `Int` and `Float64`, at an element of a `Vector{Any}`: a closed build resolves it by the types
# counted at the place (a set by use, compiler §7.6), a session leaves it to dispatch (the methods do not cover `Any`).
# The report's session sites are the record's calls left to run time (compiler §3.4), by one rule with the code's bits:
# a lookup that does not cover its call leaves the rest to dispatch (T-202 retired: the session walk took a call with
# matches as resolved, covering or not, and listed no site).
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
@assert !isfullytyped(r; session = true) "a session leaves g to dispatch"
s = only(r.session_sites)
@assert occursin("g(::Any)", s.call) && s.line == 21 "the site is the call of g, at its line: $(s.call) at $(s.line)"
@assert any(c -> occursin("an element of Vector{Any}", c), s.cause) "its root cause: an element of the Vector{Any} the loop iterates"
println("n110_session_sites: OK")
