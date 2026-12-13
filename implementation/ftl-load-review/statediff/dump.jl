# statediff: after a load, every method's dispatch state (the fast-path bits, the interference list), one line each,
# for comparing the load under the cut's masks (FTL_CUT, julia ftl-load) against the walk in full (FTL_CUT=0).
#   FTL_CUT=<mask> julia --project=<env> dump.jl <out> <package> [<package> ...]
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
out = popfirst!(ARGS)
for p in ARGS; Core.eval(Main, :(using $(Symbol(p)))); end
key(m::Method) = string(m.module, ".", m.name, " ", m.sig)
lines = String[]
Base.visit(Core.methodtable) do m
    m isa Method || return
    l = String[]
    itf = m.interferences
    for k in 1:length(itf)
        isassigned(itf, k) || continue
        x = itf[k]; x isa Method && push!(l, key(x))
    end
    sort!(l)
    push!(lines, string(key(m), "\t", Int(m.dispatch_status), "\t", join(l, " | ")))
end
sort!(lines)
open(out, "w") do io; foreach(x -> println(io, x), lines); end
println("dumped ", length(lines), " methods to ", out)
