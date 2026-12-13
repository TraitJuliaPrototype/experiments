# Gate (W-192 FT-A1; compiler §5.5): a pattern a walk derives at an image's activation is walked, though it is bounded by
# a set new with the image and its bottom instance holds no value. The image's set S8 joins an older set X8 with an older
# method k(::X8); H8{Z}, Compiled{Z} and Dynamic{Z}, each bounded by S8, are members of S8; the older type M8 joins S8.
# Code compiled before the image at H8{M8}, Compiled{M8} and Dynamic{M8} (values older code holds) must select k(::X8)
# after the image loads (probe P8, experiments/implementation/fta1/probes/p8.jl, run as an image in a fresh depot).
#     julia --project=<experiments/implementation> n107_derived_pattern_older_instance.jl
dir = normpath(joinpath(@__DIR__, "..", "fta1", "probes"))
proj = normpath(joinpath(@__DIR__, ".."))
depot = mktempdir()
cmd = `$(Base.julia_cmd()) --startup-file=no --project=$proj $(joinpath(dir, "p8.jl")) image`
env = merge(Dict(k => v for (k, v) in ENV),
            Dict("JULIA_DEPOT_PATH" => depot * ":" * join(DEPOT_PATH[2:end], ":") * ":", "JULIA_PKG_OFFLINE" => "true"))
delete!(env, "JULIA_MEMBERSHIP_MOVE1")
out = try
    read(pipeline(setenv(cmd, env); stderr = devnull), String)
finally
    rm(depot; recursive = true, force = true)
end
m = match(r"P8 image move1=\S+: stale (\d+)", out)
m === nothing && (println(out); error("n107: the probe did not report"))
n = parse(Int, m.captures[1])
n == 0 || (println(out); error("n107: $n stale answers at a derived pattern's older instances"))
println("n107_derived_pattern_older_instance: OK")
