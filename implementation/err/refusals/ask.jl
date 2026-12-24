# ask.jl <program.jl> : what the check says of the program's `main`: the verdict, the entries, and the full list of refused calls
using TraitWorld
include(ARGS[1])
let r = fully_typed(main, (Vector{String},)), text = sprint(show, MIME"text/plain"(), r)
    stage = hasproperty(r, :causes)
    println("VERDICT ", isfullytyped(r) ? "ok" : "refused $(length(r.sites)) + $(length(r.nomethods))")
    println("LINES ", count('\n', text) + 1)
    if stage
        println("ENTRIES ", length(r.causes))
        println("WHOLE ", sort!(reduce(vcat, (c.calls for c in r.causes); init = Int[])) == collect(eachindex(r.sites)))
        println("BYNAME ", join(first.(r.by_name), ", "))
    end
    for l in sort!([string(basename(String(s.file)), ":", s.line, " ", replace(replace(s.call, r"\s+" => " "), r"%\d+|φ|#=.*?=#" => "%")) for s in r.sites]); println("SITE ", l); end
    println("TEXT"); println(text)
end
exit(0)      # (a program with `@main` would run here)
