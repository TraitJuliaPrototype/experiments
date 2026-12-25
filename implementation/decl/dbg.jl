# dbg.jl <regex>: the whole faults of the pairs of a cases file (declared.jl) that the regex names
using TraitWorld
const C = Any[]
long(l) = (m = match(r"^((?:@inline )?[\w.!]+\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
longs(s) = join(long.(split(s, '\n')), "\n")
c(n, want, body, calls...; dep = "", plain = "", after = "", mode = "@enforce_fully_typed", kind = "") = push!(C, (; n, body, calls))
include(joinpath(@__DIR__, get(ENV, "CASES", "declared.jl")))
for (k, q) in enumerate(C)
    occursin(Regex(ARGS[1]), q.n) || continue
    println("== ", q.n)
    try; include_string(Main, "module X$k\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$(longs(q.body))\nend"); println("passes")
    catch e; while e isa LoadError; e = e.error; end; println(first(sprint(showerror, e), 1500)); end
end
