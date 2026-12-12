# The review of FT-S1 (2026-12-12): probes beyond the corpus's format.
#     julia --startup-file=no --project=<TraitWorld tree> probes.jl [N]
using TraitWorld
println("probes: julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ",
        readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`))
N = length(ARGS) >= 1 ? parse(Int, ARGS[1]) : 40
inner(e) = (while e isa LoadError; e = e.error; end; e)

println("=== P1 is_declared_type")
for T in (Vector{Union{Int, Missing}}, Union{Int, Missing}, Vector{Any})
    println("  ", T, ": ", try TraitWorld.is_declared_type(T) catch e; e end)
end

println("=== P2 a refused redefinition after the module's end: what is left")
include_string(Main, """
module RD
using TraitWorld
@enforce_fully_typed @trait_module
export Sq, describe, say
struct Sq; s::Float64; end
@declare describe(x::Sq)::String
describe(x::Sq) = "s"
function say(x::Sq)::String
    return describe(x)
end
end
""")
println("  before: say(Sq(1.0)) = ", repr(RD.say(RD.Sq(1.0))))
try
    Core.eval(RD, :(describe(x::Sq) = 1))
    println("  the redefinition defines")
catch e
    println("  the redefinition is refused: ", typeof(inner(e)))
end
println("  hasmethod(describe, (Sq,)) = ", hasmethod(RD.describe, Tuple{RD.Sq}))
println("  after: say(Sq(1.0)) = ", try repr(RD.say(RD.Sq(1.0))) catch e; "raises " * string(typeof(e)) end)

println("=== P3 rule 10 after definitions in Main: N show methods, one after another")
ts = Float64[]
for i in 1:N
    t = time()
    Core.eval(Main, Meta.parse("begin struct ST$i; x::Int; end; Base.show(io::IO, t::ST$i) = print(io, \"ST\", t.x); end"))
    push!(ts, time() - t)
end
q(r) = round(sum(ts[r]) / length(r) * 1000; digits = 1)
println("  N = $N: per definition, ms: first 5 ", q(1:5), "; ", N ÷ 2 - 2, ":", N ÷ 2 + 2, " ", q(N ÷ 2 - 2:N ÷ 2 + 2), "; last 5 ", q(N - 4:N),
        "; total ", round(sum(ts); digits = 2), " s")
R = isdefined(TraitWorld, :_RULE10_REACH) ? TraitWorld._RULE10_REACH : nothing
R === nothing || println("  _RULE10_REACH: ", length(R), " functions; show's methods noted: ", length(get(R, typeof(show), [])),
                          "; print's: ", length(get(R, typeof(print), [])), "; write's: ", length(get(R, typeof(write), [])))
