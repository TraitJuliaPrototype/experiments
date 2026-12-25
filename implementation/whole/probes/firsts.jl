# load, the first table shown, the first histogram saved: one process, milliseconds
t0 = time_ns(); using TraitTables, TraitCSV, TraitMakie; t1 = time_ns()
show(stdout, MIME"text/plain"(), TraitCSV.read(ARGS[1])); t2 = time_ns()
t = TraitCSV.read(ARGS[1]); save(joinpath(ENV["TMPDIR"], "h$(getpid()).png"), hist(dropmissing(t, :conc).conc; bins = 30)); t3 = time_ns()
println("\nT ", ENV["ARM"], " load ", (t1 - t0) / 1e6, " table ", (t2 - t1) / 1e6, " histogram ", (t3 - t2) / 1e6, " total ", (t3 - t0) / 1e6)
