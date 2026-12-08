# E-566: the whole program's run-time sites (verify_main, the walk unbounded as for a build) of each program,
# written as TSV for the patterns: program, kind, the package of the site's file, file:line, the call, the root cause.
#     julia --project=forks/env_forks classify.jl <prog.jl> <name> <out.tsv>
using TraitWorld
prog, name, out = ARGS
include(prog)
f = getfield(Main, Symbol(name))
t0 = time()
r = Base.invokelatest(verify_main, f, (Vector{String},); entrypoints = false)
println("verify_main $name: ", length(r.targets), " targets, ", length(r.holes), " run-time sites, complete ", r.complete, ", ",
        round(time() - t0; digits = 1), " s")
pkg(file) = (m = match(r"forks/(\w+)/src", file); m !== nothing ? m.captures[1] :
             occursin("TraitWorld", file) ? "TraitWorld" : startswith(file, "REPL") || endswith(file, "$name.jl") ? "program" :
             occursin("/stdlib/", file) || !occursin('/', file) ? "Base" : (m2 = match(r"packages/(\w+)/", file); m2 === nothing ? file : m2.captures[1]))
clean(s) = replace(s, r"\s+" => " ", '\t' => ' ')
open(out, "w") do io
    for h in r.holes
        # the nearest step of the cause in the packages' or the program's code: where a site in Base is reached from
        entry = something(findfirst(c -> occursin(r"forks/|/prog/|REPL", c), h.cause), 0)
        println(io, join((name, h.kind, pkg(string(h.file)), string(h.file, ":", h.line), clean(first(h.call, 200)),
                          clean(isempty(h.cause) ? "" : first(last(h.cause), 200)),
                          entry == 0 ? "" : clean(first(replace(h.cause[entry], r"/\S*/forks/" => "forks/"), 200))), '\t'))
    end
end
exit(0)   # the programs define `(@main)`: a script would run it at its end
