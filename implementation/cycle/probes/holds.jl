# holds.jl <package…>: after the loads, the code of all images by class, and whether a world runs it.
for p in ARGS; Core.eval(Main, :(import $(Symbol(p)))); end
d = Dict{String,Vector{Int}}()
Base.visit(Core.methodtable) do m; m isa Method || return
    for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; c = mi.cache
        while true
            if c.owner === nothing; k = string(c.flags & 0x20 != 0 ? "facts" : "plain", c.flags & 0x10 != 0 ? ", rests on facts" : ""); v = get!(d, k, [0, 0]); v[c.max_world == typemax(UInt) ? 1 : 2] += 1; end
            isdefined(c, :next) || break; c = c.next; end; end; end
for (k, v) in sort!(collect(d)); println("HOLD ", k, ": ", v[1], ", ended ", v[2]); end
