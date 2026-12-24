# start.jl <directory>: seconds of a whole run, the middle and the smallest of 30, the programs taken in turn after one run each
dir = ARGS[1]; O = joinpath(@__DIR__, "..", "..", "..", "bin-root", "out"); csv = joinpath(@__DIR__, "..", "..", "..", "bin-root", "work", "visit2.csv")
runs = ["target, bundle" => `$O/target/bin/target $csv`, "target, no bundle" => `$O/plain/now $csv`,
        "target, bundle, a file that is not there" => `$O/target/bin/target none.csv`, "target, no bundle, a file that is not there" => `$O/plain/now none.csv`]
quiet(c) = run(pipeline(ignorestatus(setenv(c, "JULIA_DEPOT_PATH" => joinpath(@__DIR__, "..", "..", "..", "..", ".julia-depot"), "HOME" => dir; dir)); stdout = devnull, stderr = devnull))
t = Dict(k => Float64[] for (k, _) in runs)
foreach(r -> quiet(r[2]), runs)
for _ in 1:30, (k, c) in runs; push!(t[k], @elapsed quiet(c)); end
println(gethostname(), ", load ", first(split(read("/proc/loadavg", String))))
for (k, _) in runs; s = sort(t[k]); println(k, ": middle ", round(s[15]; digits = 3), " s, smallest ", round(s[1]; digits = 3), " s"); end
