# ne3: one precompile of a core with the bounds engine (warn mode), Julia's compile trace of the check in that process
# (`JULIA_TW_TRACE_COMPILE=1`, each method compiled with its time) and the check's own line; then the trace summed as
# compiled.jl sums it. The dependencies' images exist (gt39.sh's warm-up).
#     julia --project=<env> pctrace.jl <package> <module> <trace file>
pkg, modname, tracefile = ARGS
J = joinpath(Sys.BINDIR, "julia")
env = copy(ENV); env["JULIA_TW_PACKAGE_CHECK"] = modname; env["JULIA_TW_ENGINE"] = "bounds"; env["JULIA_TW_TRACE_COMPILE"] = "1"
code = "t = time(); Base.compilecache(Base.identify_package(\"$pkg\")); println(\"TIME \", time() - t)"
txt = read(pipeline(setenv(`$J --startup-file=no --project=$(Base.active_project()) -e $code`, env); stderr = stdout), String)
write(tracefile, txt)
println("pctrace.jl ", modname, ": julia ", Base.GIT_VERSION_INFO.commit_short, "; node ", gethostname(), "; load ", strip(read("/proc/loadavg", String)))
for l in split(txt, '\n')
    (startswith(l, "TIME") || startswith(l, "[package check]")) && println(l)
end
lines = filter(l -> occursin("precompile(", l), split(txt, '\n'))
byfn = Dict{String,Tuple{Int,Float64}}(); tot = 0.0
for l in lines
    m = match(r"#=\s*([0-9.]+)\s*ms\s*=#\s*precompile\(Tuple\{(?:typeof\()?([^,})]+)(?:\)?, ([^,})]+))?", l)
    m === nothing && continue
    ms = parse(Float64, m.captures[1]); f = string(m.captures[2], m.captures[3] === nothing ? "" : string(" (", first(m.captures[3], 50), ")"))
    global tot += ms
    b = get(byfn, f, (0, 0.0)); byfn[f] = (b[1] + 1, b[2] + ms)
end
println("compiled during the check: ", length(lines), " statements, ", round(tot / 1000; digits = 2), " s in all")
for (k, v) in sort(collect(byfn); by = x -> -x[2][2])[1:min(40, end)]
    println("  ", rpad(first(k, 110), 110), " ", lpad(v[1], 5), "  ", round(v[2] / 1000; digits = 3))
end
