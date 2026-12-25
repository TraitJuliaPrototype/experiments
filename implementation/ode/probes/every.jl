# every.jl: how much code of the ports' images is lost because it recorded "every membership of a set" (README, "The first solve"): counted over the four ports loaded together
import TraitWorld, TraitDifferentialEquations, TraitTables, TraitCSV, TraitMakie
one(s, n) = first(replace(string(s), r"\s+" => " ", "TraitWorld." => ""), n)
function every(sig)
    Base.Compiler.is_absence_sig(sig) || return false
    p = (Base.unwrap_unionall(sig)::DataType).parameters[3]
    return p isa DataType && p.name === Type.body.name && p.parameters[1] isa TypeVar && p.parameters[1].ub === Any
end
function main()
    lost = Dict{Symbol,Int}(); wide = Dict{Symbol,Int}(); sets = Dict{String,Int}(); below = 0; roots = IdSet{Any}(); all = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            c = mi.cache
            while true
                c.owner === nothing && c.min_world > 1 && c.max_world == 0 && isdefined(c, :edges) && push!(all, c)
                isdefined(c, :next) || break; c = c.next
            end
        end
    end
    for c in all
        p = nameof(Base.moduleroot(Base.Compiler.get_ci_mi(c).def.module)); lost[p] = get(lost, p, 0) + 1
        w = [c.edges[j+1] for j in 1:length(c.edges)-1 if c.edges[j] === 0 && every(c.edges[j+1])]
        isempty(w) && continue
        push!(roots, c); wide[p] = get(wide, p, 0) + 1; for x in w; k = one(x, 160); sets[k] = get(sets, k, 0) + 1; end
    end
    while true          # what rests on them
        n = length(roots)
        for c in all; c in roots || (any(e -> e in roots, c.edges) && push!(roots, c)); end
        length(roots) == n && break
    end
    println("EVERY\tcode instances of the images that no world runs: ", length(all), ", by module of the method ", sort!(collect(lost); by = last, rev = true))
    println("EVERY\tof these recorded every membership of a set: ", sum(values(wide); init = 0), ", with what rests on them ", length(roots), "; by module ", sort!(collect(wide); by = last, rev = true))
    for (k, v) in sort!(collect(sets); by = last, rev = true); println("   ", v, "\t", k); end
end
main()
