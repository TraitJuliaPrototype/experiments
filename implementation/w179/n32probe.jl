using Traits
include(joinpath(@__DIR__, "..", "gates", "util.jl"))
@trait X
struct Old end
struct New end
@implement X Old
g4(xs::X...) = :members
g4(xs...) = :any
c4o(x::Old) = g4(x, x); c4n(x::New) = g4(x, x)
o, n = Old(), New()
@assert c4o(o) === :members && c4n(n) === :any
show_cis(f) = [(c.def.specTypes, c.max_world == typemax(UInt)) for c in all_cis(f) if c.owner === nothing]
println("before: g4 ", show_cis(g4), " c4o ", show_cis(c4o))
@implement X New
println("after:  g4 ", show_cis(g4), " c4o ", show_cis(c4o))
