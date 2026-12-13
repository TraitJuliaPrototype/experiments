# The corpus's rows for the activation's walk (FT-L): run a probe of this directory in a fresh process, where the
# probe's packages load as images (a depot of its own), and return the count of stale calls it prints.
#     include(".../image_probe.jl")("p1.jl", "image")  -> Int (-1 where the probe did not report)
#     a script path is relative to this directory; further arguments follow the script; raw = true returns the output
(script, args...; env = Dict{String,String}(), raw = false) -> begin
    dir = @__DIR__
    proj = normpath(joinpath(dir, "..", ".."))   # experiments/implementation (the package Traits)
    depot = mktempdir()
    cmd = `$(Base.julia_cmd()) --startup-file=no --project=$proj $(normpath(joinpath(dir, script))) $(collect(args))`
    e = merge(Dict(k => v for (k, v) in ENV), env,
              Dict("JULIA_DEPOT_PATH" => depot * ":" * join(DEPOT_PATH[2:end], ":") * ":", "JULIA_PKG_OFFLINE" => "true"))
    out = try
        read(pipeline(setenv(cmd, e); stderr = devnull), String)
    catch err
        string(err)
    finally
        rm(depot; recursive = true, force = true)
    end
    raw && return out
    m = match(r"stale (\d+)", out)
    m === nothing && (println(stderr, out); return -1)
    return parse(Int, m.captures[1])
end
