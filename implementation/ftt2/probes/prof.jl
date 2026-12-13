# The Opus review of FT-T2, probe P (§5): where the stage's 2 to 6 % (E-591) could be. The package check warm once, then
# once under the sampling profiler; the inclusive share of the samples whose stack holds each function the stage added
# or changed. julia --project=<env> prof.jl <package> <module>
pkg, modname = ARGS[1], ARGS[2]
using TraitWorld, Profile
@eval using $(Symbol(pkg))
P = getfield(@__MODULE__, Symbol(pkg))
M = Symbol(pkg) == Symbol(modname) ? P : getfield(P, Symbol(modname))
println("probe P: ", M, "; julia ", Base.GIT_VERSION_INFO.commit_short, "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)))
t = @elapsed TraitWorld.check_fully_typed(M; own = true); println("warm run 1: ", round(t; digits = 2), " s")
Profile.init(n = 10^7, delay = 0.002)
t = @elapsed @profile TraitWorld.check_fully_typed(M; own = true); println("profiled run: ", round(t; digits = 2), " s")
io = IOBuffer()
Profile.print(IOContext(io, :displaysize => (100000, 1000)); format = :flat, sortedby = :count, C = false, mincount = 1)
txt = String(take!(io))
write(joinpath(@__DIR__, "..", "logs", "prof-flat-" * modname * ".txt"), txt)
m = match(r"Total snapshots: (\d+)", txt); total = m === nothing ? 0 : parse(Int, m[1])
println("total snapshots ", total, " (flat counts: the snapshots in which a frame of the function occurs; recursion counts each frame)")
names = ["_set_entries_at", "_same_type_trait", "_bounded_standin!", "standin_set", "operation_entry_result",
         "_standin_operation", "_outside_declarations", "_boundary!", "_check_contract!", "operation_entries!",
         "declared_operation_result", "typeinf", "check_signature", "check_fully_typed"]
for n in names
    c = 0
    for l in split(txt, '\n')
        f = split(strip(l))
        length(f) >= 5 || continue
        any(w -> w == n || startswith(w, n * "(") || endswith(w, "." * n) || occursin("." * n * "(", w), f) || continue
        c = max(c, something(tryparse(Int, f[1]), 0))
    end
    println(rpad(n, 28), lpad(c, 8), lpad(round(100 * c / max(total, 1); digits = 1), 7), " %")
end
