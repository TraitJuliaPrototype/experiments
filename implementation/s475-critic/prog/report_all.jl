# E-905 (d): the named-part report (prog/named_parts.jl) over every method loaded: what it would print for the library
# and the ports as they are.
#     julia report_all.jl [package...]            on the stage's build (`fix`)
include(joinpath(@__DIR__, "named_parts.jl"))
for p in ARGS; Core.eval(Main, :(using $(Symbol(p)))); end
hasset(@nospecialize(t)) = ccall(:jl_has_open_set, Cint, (Any,), t) != 0
const byf = IdDict{Any,Vector{Method}}()
let n = 0, withset = 0, twins = 0, failed = 0, out = String[]
    for m in Base.MethodList(Core.methodtable)
        push!(get!(byf, Base.unwrap_unionall(m.sig).parameters[1], Method[]), m); n += 1
    end
    for (f, ms) in byf
        any(m -> hasset(m.sig), ms) || continue
        withset += count(m -> hasset(m.sig), ms)
        for m in ms
            hasset(m.sig) || continue
            try twins += closed_twin(m) !== nothing catch; failed += 1 end
        end
        hs = try hidden_parts(ms) catch e; failed += 1; String[] end
        for h in hs; push!(out, string(ms[1].module, ".", ms[1].name, ": ", h)); end
    end
    println("methods $n, functions $(length(byf)), packages: $(join(ARGS, " "))")
    println("methods with a trait in the signature $withset; of them with a closed twin $twins; not judged $failed; reports $(length(out))")
    foreach(l -> println("    ", l), first(sort!(out), 40))
end
