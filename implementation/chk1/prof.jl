# chk1: where the engine's time goes on ODECore: SETTING=on one.sh (ENVP: a demo environment) prof.jl <label>
using TraitWorld, Profile
import TraitDifferentialEquations as O
check_bounds(O.ODECore); GC.gc()
TraitWorld.Bounds.reset!(); println("warm: ", @elapsed(check_bounds(O.ODECore))); TraitWorld.Bounds.reset!(); GC.gc()
Profile.init(n = 10^8, delay = 0.002); @profile check_bounds(O.ODECore)
Profile.print(IOContext(stdout, :displaysize => (4000, 200)); format = :flat, sortedby = :count, mincount = 80, combine = true)

println("---- C frames"); Profile.print(IOContext(stdout, :displaysize => (4000, 200)); format = :flat, sortedby = :overhead, mincount = 30, combine = true, C = true)
println("---- under the line of the library's with the most time of its own")
let (data, lidict) = Profile.retrieve(; include_meta = false), cnt = Dict{String,Int}(), bt = UInt64[]
    line(f) = string(basename(string(f.file)), ":", f.line)
    self = Dict{String,Int}(); chains = Dict{String,Dict{String,Int}}()
    for ip in data
        if ip == 0
            fs = [f for i in bt for f in lidict[i]]
            j = findfirst(f -> occursin("bounds.jl", string(f.file)) || occursin(r"Compiler|\./", string(f.file)) && !f.from_c, fs)
            if j !== nothing && occursin("bounds.jl", string(fs[j].file))
                k = line(fs[j]); self[k] = get(self, k, 0) + 1
                c = join([string(f.func) for f in fs[max(1, j - 6):j-1]], " < "); d = get!(Dict{String,Int}, chains, k); d[c] = get(d, c, 0) + 1
            end
            empty!(bt)
        else push!(bt, ip) end
    end
    for (k, n) in first(sort!(collect(self); by = x -> -x[2]), 6)
        println(k, "  ", n); foreach(x -> println("    ", x[2], "  ", x[1]), first(sort!(collect(chains[k]); by = x -> -x[2]), 8))
    end
end
