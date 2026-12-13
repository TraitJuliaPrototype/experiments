# FT-L: what the activation's walks invalidate at `using TraitWorld` in a fresh process (Julia's invalidation log):
# the invalidated instances, grouped by the replayed method that ended them.
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))   # ftl-load only
inv = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
t = time(); using TraitWorld; t = time() - t
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
st(i) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), i))
println("using TraitWorld: ", round(t, digits = 3), " s; replays ", st(1), " specs ", st(4), " caches ", st(5),
        " left out ", st(7), " walked for a bottom instance ", st(8), " derived ", st(9), " derived max ", st(10), haskey(ENV, "FTL_CUT") ? string(" cut ", ENV["FTL_CUT"], ": variable at the image's sets ", st(11), " repeats ", st(12), " walks repeated ", st(13)) : "")
# the log: instances (with depths) then the cause and its tag
tags = Dict{String,Int}(); bycause = Dict{Any,Int}(); pending = 0; nmi = 0
for x in inv
    if x isa Core.MethodInstance || x isa Core.CodeInstance
        global pending += 1; global nmi += 1
    elseif x isa String
        tags[x] = get(tags, x, 0) + 1
    elseif x isa Method || x isa Type
        bycause[x] = get(bycause, x, 0) + pending; global pending = 0
    end
end
println("invalidation log: ", length(inv), " entries, ", nmi, " instances; tags ", tags)
for (c, n) in sort(collect(bycause); by = last, rev = true)[1:min(end, 40)]
    println("  ", n, "  ", c)
end
# the invalidated instances themselves, for comparing runs
open(get(ENV, "FTL_INVLIST", "/dev/null"), "w") do io
    for x in inv
        (x isa Core.MethodInstance || x isa Core.CodeInstance) && println(io, x isa Core.CodeInstance ? x.def : x)
    end
end
