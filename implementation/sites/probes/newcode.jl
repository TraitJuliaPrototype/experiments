# newcode.jl: the compiler's own code that this process holds beside the system image's: what loaded images brought and what
# the session made, by owner; `run` counts the code that can be called. Include it as the last input of a session.
let world = unsafe_load(cglobal(:jl_typeinf_world, UInt)), d = Dict{String,Int}(), names = Dict{String,Vector{String}}()
    inside(m) = (while true; m === Base.Compiler && return true; p = parentmodule(m); p === m && return false; m = p; end)
    Base.visit(Core.methodtable) do m
        m isa Method && inside(m.module) || return
        for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; c = mi.cache
            while true
                img = ccall(:jl_object_in_image, UInt8, (Any,), c) != 0
                sys = c.min_world <= world
                own = c.owner === nothing ? "julia's" : string("owner ", first(string(c.owner isa Symbol ? c.owner : typeof(c.owner)), 40))
                k = string(sys && img ? "system image" : img ? "a package's image" : sys ? "session, in the compiler's world" : "session, in a later world", ", ", own,
                           sys && img ? (c.max_world == typemax(UInt) ? ", kept" : ", ended for later worlds") : "")
                d[k] = get(d, k, 0) + 1
                c.invoke != C_NULL && (d[k * ": run"] = get(d, k * ": run", 0) + 1)
                (img || length(get!(names, k, String[])) >= 12) || push!(names[k], first(string(mi.specTypes), 200))
                isdefined(c, :next) || break; c = c.next
            end
        end
    end
    for (k, v) in sort!(collect(d)); println("CODE\t", v, "\t", k); end
    for (k, v) in names, s in v; println("NAME\t", k, "\t", s); end
end
