using Profile
include("/p/projects/coen/julia-trait-bound/wt/mem-exp/implementation/mem/programs/target.jl")
const TW = TraitWorld
check() = (t = time(); r = fully_typed(main, (Vector{String},)); println("CHECK ", isfullytyped(r), " ", round(time() - t; digits = 2), " s"))
Profile.init(n = 10^8, delay = 0.002)
function flat()
    data, lidict = Profile.retrieve()
    incl = Dict{String,Int}(); self = Dict{String,Int}(); n = 0
    seen = Set{String}(); first_ = true
    for ip in data
        if ip == 0; first_ || (n += 1); foreach(k -> incl[k] = get(incl, k, 0) + 1, seen); empty!(seen); first_ = true; continue; end
        for f in get(lidict, ip, [])
            k = string(f.func, "@", basename(string(f.file)))
            first_ && (self[k] = get(self, k, 0) + 1); first_ = false
            push!(seen, k)
        end
    end
    println("samples ", n)
    for (k, v) in sort!(collect(incl); by = last, rev = true); (occursin("closed", k) || occursin("forgotten", k) || occursin("typeinf", k)) && v > n ÷ 200 && println("  ", v, "  self ", get(self, k, 0), "  ", k); end
    println("-- self"); for (k, v) in first(sort!(collect(self); by = last, rev = true), 25); println("  ", v, "  ", k); end
end
for i in 1:3
    TW._drop_kept_checks!(); Profile.clear(); i == 2 ? check() : @profile check()
    i == 2 || flat()
end
