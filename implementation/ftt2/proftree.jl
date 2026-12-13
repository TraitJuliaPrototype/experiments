# FT-T2 after the review (E-591): below which line of the library the stage's added check time lies. The package check
# warm once, then once under the sampling profiler; the tree profile (C frames, at least 10 snapshots) written to logs/,
# and the subtree under each frame whose text matches the pattern.
#     julia --project=<env> proftree.jl <package> <module> <label> <pattern>
pkg, modname, label, pat = ARGS[1], ARGS[2], ARGS[3], ARGS[4]
using TraitWorld, Profile
@eval using $(Symbol(pkg))
P = getfield(@__MODULE__, Symbol(pkg))
M = Symbol(pkg) == Symbol(modname) ? P : getfield(P, Symbol(modname))
println("probe T ", label, ": ", M, "; julia ", Base.GIT_VERSION_INFO.commit_short, "; node ", gethostname(), "; load ",
        strip(read("/proc/loadavg", String)))
TraitWorld.check_fully_typed(M; own = true)
Profile.init(n = 2 * 10^7, delay = 0.005)
@profile TraitWorld.check_fully_typed(M; own = true)
io = IOBuffer()
Profile.print(IOContext(io, :displaysize => (100000, 400)); format = :tree, C = true, mincount = 10, maxdepth = 400)
txt = String(take!(io))
f = joinpath(@__DIR__, "logs", "proftree-" * label * ".txt")
write(f, txt)
ls = split(txt, '\n')
ind(l) = (m = match(r"^[ ╎│┌└├─+]*", l); length(m.match))
for (i, l) in enumerate(ls)
    occursin(pat, l) || continue
    d = ind(l)
    println("== ", strip(l)[1:min(end, 200)])
    for j in i+1:min(i + 400, length(ls))
        ind(ls[j]) <= d && break
        println(first(rstrip(ls[j]), 220))
    end
end
