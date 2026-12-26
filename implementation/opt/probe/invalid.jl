# How much of Julia's own compiled code do the type's methods of Base's functions end when they are defined?   julia invalid.jl
src = read(joinpath(@__DIR__, "Options.jl"), String)
M = Module(:Host); Core.eval(M, :(using Base))
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
include(joinpath(@__DIR__, "Options.jl"))
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
# the list holds, per new method, the instances ended; the method itself comes after them, with "jl_method_table_insert"
per = Dict{String,Int}(); ended = Set{Any}(); pending = Core.MethodInstance[]
for x in log
    x isa Core.CodeInstance && (x = x.def)
    if x isa Core.MethodInstance; push!(pending, x)
    elseif x isa Method; k = string(x.name, "  ", x.sig); isempty(pending) || (per[k] = length(unique(pending)); union!(ended, pending)); empty!(pending); end
end
println("julia ", VERSION, ": ", length(ended), " instances ended in all, by ", length(per), " methods; the log has ", length(log), " entries")
for (k, n) in sort(collect(per); by = last, rev = true); println(lpad(n, 6), "  ", first(k, 160)); end
by = Dict{String,Int}(); for mi in ended; k = string(Base.moduleroot(mi.def.module), mi.def.module === Base ? "" : string(" (", mi.def.module, ")")); by[k] = get(by, k, 0) + 1; end
println("  whose: ", join((string(k, " ", n) for (k, n) in first(sort(collect(by); by = last, rev = true), 8)), ", "))
