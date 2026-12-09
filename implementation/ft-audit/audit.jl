# The audit of one package (FT-0; see README.md):
#     julia --project=<env> audit.jl <label> <module> [<lcov tracefile>] [--surface] [--slice i/n]
# <module>: the package's module, or a submodule (`Tables.ColumnCore`), loaded with `using <top>`.
# Writes logs/audit-<label>[-i].tsv (a row per method) and logs/audit-<label>[-i].txt (the summary).
const HERE = @__DIR__
include(joinpath(HERE, "ftaudit.jl"))
using .FTAudit
using TraitWorld
label, modpath = ARGS[1], ARGS[2]
rest = ARGS[3:end]
lcov = something(findfirst(a -> endswith(a, ".info"), rest), 0)
covfile = lcov == 0 ? nothing : rest[lcov]
surface_only = "--surface" in rest
si = findfirst(==("--slice"), rest)
slice = si === nothing ? (1, 1) : Tuple(parse.(Int, split(rest[si + 1], "/")))
top = Symbol(split(modpath, ".")[1])
t0 = time()
const TWCOMMIT = readchomp(`git -C $(get(ENV, "TW_TREE", joinpath(@__DIR__, "..", "..", "..", "TraitWorld"))) rev-parse --short HEAD`)   # at the start
@eval using $top
root = Core.eval(Main, Meta.parse(modpath))::Module
println("loaded ", modpath, " in ", round(time() - t0; digits = 1), " s; julia ", Base.GIT_VERSION_INFO.commit_short,
        "; TraitWorld ", TWCOMMIT, " (", pkgdir(TraitWorld), ")",
        "; node ", gethostname(), "; load ", read("/proc/loadavg", String),
        "the stand-in: ", FTAudit.LIBSTANDIN ? "the library's (TraitWorld.Opaque)" : "the tool's")
flush(stdout)
FTAudit.existential_seeds!(FTAudit.loaded_traits())
println("stand-in members at the traits' open parameters: ", length(FTAudit.EXIST_SEEDS), ": ",
        join([string(P, " <- ", M) for (P, M) in FTAudit.EXIST_SEEDS], "; "))
ms = FTAudit.package_methods(root)
nmach = count(x -> x[2] === :machinery, ms)
filter!(x -> x[2] !== :machinery, ms)
println("the library's machinery (methods its macros define, functions of the library or Core), not audited: ", nmach)
surface_only && filter!(x -> x[2] !== :internal, ms)
# internal methods with no open variable need no check: they are checked through their callers
i, n = slice
todo = [x for (j, x) in enumerate(ms) if (j - 1) % n == i - 1]
println("methods: ", length(ms), "; this slice ", length(todo)); flush(stdout)
rows = FTAudit.Row[]
const nerr = Ref(0)
for (j, (m, kind)) in enumerate(todo)
    t = time()
    r = try
        FTAudit.audit_method(m, root, kind)
    catch err
        println("ERROR at ", m, ": ", first(sprint(showerror, err), 300))
        nerr[] += 1; nerr[] <= 3 && Base.show_backtrace(stdout, catch_backtrace()); println(); flush(stdout)
        continue
    end
    push!(rows, r)
    dt = time() - t
    dt > 20 && println("  slow: ", round(dt; digits = 1), " s ", FTAudit.sigstr(m))
    j % 50 == 0 && (println("  ", j, " of ", length(todo), " at ", round(time() - t0; digits = 0), " s"); flush(stdout))
end
cov = covfile === nothing ? nothing : FTAudit.read_lcov(covfile)
suffix = n == 1 ? "" : "-$(i)of$(n)"
open(joinpath(HERE, "logs", "audit-$(label)$(suffix).tsv"), "w") do io
    FTAudit.write_rows(io, rows, cov)
end
open(joinpath(HERE, "logs", "audit-$(label)$(suffix).txt"), "w") do io
    println(io, "julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", TWCOMMIT, " (at the start)",
            "; ", modpath, "; ", Libc.strftime("%Y-%m-%d %H:%M", time()), "; node ", gethostname(), "; ", round(time() - t0; digits = 0), " s")
    println(io, "the library's machinery, not audited: ", nmach, " methods")
    FTAudit.summarize(io, label, rows, cov)
end
print(read(joinpath(HERE, "logs", "audit-$(label)$(suffix).txt"), String))
