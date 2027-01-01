# Question 1: what an image already records of its package: the packages its own source asks for (`requires` of the cache header), beside everything that was loaded when it was built (what `jl_module_knows` reads).    julia --project=<work> q1_lists.jl
for p in ("TraitTables", "TraitCSV", "TraitMakie", "ODECore", "TraitDifferentialEquations")
    fs = [joinpath(d, "compiled", "v1.13", p, f) for d in DEPOT_PATH[1:1] if isdir(joinpath(d, "compiled", "v1.13", p)) for f in readdir(joinpath(d, "compiled", "v1.13", p)) if endswith(f, ".ji")]
    isempty(fs) && (println(p, ": no image in this depot"); continue)
    h = open(io -> (Base.isvalid_cache_header(io); Base.parse_cache_header(io, fs[1])), fs[1])
    asks = unique!([last(r).name for r in h[2][3]]); loaded = [first(r).name for r in h[3]]
    traits = count(n -> startswith(n, "Trait") || n == "ODECore", loaded)
    println(p, ": its source asks for ", length(asks), " packages (", join(first(sort(asks), 14), ", "), "); loaded when it was built: ", length(loaded), ", of them ", traits, " of the workspace's trait packages")
end
