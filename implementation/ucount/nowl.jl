# copies env and env-ode to *-nowl with every package's PrecompileTools workload switched off: julia nowl.jl <scratch>
using TOML
for e in ("env", "env-ode")
    src, dst = joinpath(ARGS[1], e), joinpath(ARGS[1], e * "-nowl"); mkpath(dst)
    p = TOML.parsefile(joinpath(src, "Project.toml")); m = TOML.parsefile(joinpath(src, "Manifest.toml"))
    deps = p["deps"]; extras = Dict(n => v[1]["uuid"] for (n, v) in m["deps"] if !haskey(deps, n))
    cp(joinpath(src, "Manifest.toml"), joinpath(dst, "Manifest.toml"); force = true)
    open(io -> TOML.print(io, Dict("deps" => deps, "extras" => extras)), joinpath(dst, "Project.toml"), "w")
    open(io -> TOML.print(io, Dict(n => Dict("precompile_workload" => false) for n in [collect(keys(deps)); collect(keys(extras))])), joinpath(dst, "LocalPreferences.toml"), "w")
end
