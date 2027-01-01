# programs.jl [<shard> <of>]: usual generic programs (programs.txt: one a line, a package of one function each), is it passed? A program at a variable with no bound is asked at
# a variable bounded by a trait of its own too: nothing less passes there. One line each: `<number> any|Shape pass|<the refusal> <the program>`.     programs.sh runs an arm, programs.py compares two
using TraitWorld
const SH, OF = length(ARGS) >= 2 ? (parse(Int, ARGS[1]), parse(Int, ARGS[2])) : (0, 1)
const SHAPE = "@trait Shape begin\n area(s::Shape)::Float64\nend\nexport Shape, area\n"
function said(t, n)
    try
        include_string(Main, "module $n\nusing TraitWorld, Random, Statistics, LinearAlgebra, Printf, Dates\n@enforce_fully_typed @trait_module\nexport f\n$t\nend", "$n.jl"); "pass"
    catch e
        while e isa LoadError; e = e.error; end
        replace(sprint(showerror, e), '\n' => " / ", '\t' => ' ')
    end
end
for (i, l) in enumerate(eachline(joinpath(@__DIR__, "programs.txt")))
    i % OF == SH || continue
    t = unescape_string(l)
    println(join((i, "any", first(said(t, "P$i"), 600), l), '\t'))
    u = replace(t, r"where \{T([,}])" => s"where {T<:Shape\1")
    u == t || println(join((i, "Shape", first(said(SHAPE * u, "S$i"), 600), l), '\t'))
end
