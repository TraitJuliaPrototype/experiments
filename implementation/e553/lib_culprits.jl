# E-553: which callees keep the library's instances out of the deep class on the head (gate n36's failure):
# from each of TraitWorld's facts instances without the G2 bit, the instances below it without the bit that have a
# fault of their own (census_lib's replay of the build's predicate), by the culprit's method and module.
#     julia --project=TraitWorld e553/lib_culprits.jl
ENV["CENSUS_OWN"] = "TraitWorld"
include(joinpath(@__DIR__, "..", "w143e", "census_lib.jl"))
using TraitWorld
own = Core.CodeInstance[]
Base.visit(Core.methodtable) do m
    nameof(Base.moduleroot(m.module)) === :TraitWorld || return
    for mi in Base.specializations(m)
        mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
        ci = mi.cache
        while true
            valid(ci) && isfacts(ci) && push!(own, ci)
            isdefined(ci, :next) || break; ci = ci.next
        end
    end
end
out = filter(!bit, own)
println("TraitWorld facts instances ", length(own), ", outside the class ", length(out))
counts = Dict{String,Int}(); seen = Set{Core.CodeInstance}()
for root in out
    stack = [root]; local_seen = Set{Core.CodeInstance}()
    while !isempty(stack)
        ci = pop!(stack); ci in local_seen && continue; push!(local_seen, ci)
        fs = faults(ci)
        if !isempty(fs) && !bit(ci)
            k = string(mname(ci), " ", first(string(ci.def.specTypes), 140), " | ", join(unique(string(f.kind) for f in fs), ","), " | ", isfacts(ci) ? "facts" : "plain")
            counts[k] = get(counts, k, 0) + 1
        end
        for c in succ(ci); bit(c) || push!(stack, c); end
    end
end
for (k, n) in sort(collect(counts); by = last, rev = true)[1:min(end, 40)]; println(lpad(n, 4), "  ", k); end
