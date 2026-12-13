# FT-A1 (E-593): one load, counted. The packages loaded one after another (or, with `late <csv>` first, E-515's plain work
# with upstream CSV and DataFrames, then the library); then: the instances Julia's invalidation log names, move 1's
# counters, `tools/cachecheck`, and every method's dispatch state dumped (statediff's form) to <dump>.
#     julia --project=<env> count.jl <dump> [late <csv>] <package> […]
out = popfirst!(ARGS)
late = !isempty(ARGS) && ARGS[1] == "late"
if late
    popfirst!(ARGS); csv = popfirst!(ARGS)
    @eval using CSV, DataFrames
    Base.invokelatest(() -> (df = CSV.read(csv, DataFrame); describe(df); c = names(df)[1]; sort(df, c);
                             combine(groupby(df, names(df)[end]), c => sum); nothing))
end
sh(w) = Int(ccall(:jl_membership_shadow_stat, Csize_t, (Cint,), w))
st(w) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), w))
s0 = [sh(k) for k in 0:16]; r0 = st(1); d0 = st(0)
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
t = @elapsed for p in ARGS; Core.eval(Main, :(using $(Symbol(p)))); end
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
seen = Base.IdSet{Any}(); tags = Dict{String,Int}()
for x in log
    if x isa String
        tags[x] = get(tags, x, 0) + 1
    elseif x isa Core.CodeInstance || x isa Core.MethodInstance
        d = x isa Core.MethodInstance ? x : x.def; d isa Core.MethodInstance || (d = d.def)
        push!(seen, d)
    end
end
s1 = [sh(k) for k in 0:16]
# the ended instances, one line each (statediff's key for their method and the instance's types), for the modes' diff
open(out * ".ended", "w") do io
    for l in sort!([string(d.def isa Method ? string(d.def.module, ".", d.def.name) : string(d.def), " ", d.specTypes) for d in seen])
        println(io, l)
    end
end
println("COUNT ", join(ARGS, "+"), late ? " (late)" : "", " move1=", (m1 = ccall(:jl_set_membership_move1, Cint, (Cint,), 0); ccall(:jl_set_membership_move1, Cint, (Cint,), m1); m1),
        " | walks ", st(0) - d0, " replays ", st(1) - r0, " (older-older ", s1[9] - s0[9], ", at a new side ", s1[10] - s0[10],
        ") | walks left out ", s1[7] - s0[7], ", sets left out ", s1[8] - s0[8],
        " | ended instances ", length(seen), " | shadow: interference ", s1[1] - s0[1], " (plain ", s1[11] - s0[11], ")", ", fast path ", s1[2] - s0[2],
        " (spurious ", s1[3] - s0[3], "), cache ", s1[4] - s0[4], " (spurious ", s1[5] - s0[5], "), instance ", s1[6] - s0[6], " (the walk's own ", s1[12] - s0[12], ")",
        " | derived patterns new-side (8a) ", s1[13] - s0[13], ", held walks (8b) ", s1[17] - s0[17], ", held sets (8b) ", s1[14] - s0[14], ", M2 refusals ", s1[16] - s0[16],
        " | log tags ", join(("$k $v" for (k, v) in sort!(collect(tags); by = last, rev = true)), ", "),
        " | load ", round(1e3 * t; digits = 1), " ms (with the logs on; not a timing)")
include(joinpath(@__DIR__, "..", "..", "tools", "cachecheck", "cachecheck.jl"))
println("COUNT cachecheck ", cachecheck(; verbose = true))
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
println("COUNT dumped ", length(lines), " methods")
