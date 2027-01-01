# What the tools meet: the calls of function pointers (`foreigncall` with a computed name) in the code of a call at a box.
include(joinpath(@__DIR__, "plain.jl"))
include(joinpath(@__DIR__, "trait.jl"))
using InteractiveUtils
for (name, f, T) in (("operation at a box", Kinetics.rate, Tuple{Dynamic{Model{Float64}}, Float64}),
                     ("Callable box call", Dynamic{Callable{Tuple{Float64}, Float64}}(x -> -x), Tuple{Float64}),
                     ("operation at a box, Float64 contract", Kinetics.rate64, Tuple{Dynamic{Model64}, Float64}))
    ci, rt = only(code_typed(f, T))
    s = string(ci)
    println("== ", name, " -> ", rt, ": foreigncalls = ", count("foreigncall", s), ", split table = ", occursin("jl_split_table_ptr", s))
    for l in split(s, '\n')
        occursin(r"foreigncall|split", l) && println("   ", first(strip(l), 200))
    end
end
