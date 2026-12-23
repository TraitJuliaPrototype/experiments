# t561 (E-934): what loading a package's images verifies and drops, and the absence edge of (Callable, Type).    load.jl <package>
p = Symbol(ARGS[1]); inval = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); st = Base.ReinferUtils.debug_method_invalidation(true)
@eval using $p
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); Base.ReinferUtils.debug_method_invalidation(false)
println(p, ": invalidation log ", length(inval), ", load verification log ", length(st)); d = Dict{String,Int}()
for x in st; s = first(replace(string(x isa Core.CodeInstance ? "CI" : x), r"\s+" => " "), 150); d[s] = get(d, s, 0) + 1; end
for (s, n) in sort!(collect(d); by = last, rev = true)[1:min(end, 9)]; println("  ", n, "  ", s); end
TW = Base.root_module(Base.PkgId(Base.identify_package("TraitWorld") === nothing ? Base.UUID(0) : Base.identify_package("TraitWorld").uuid, "TraitWorld"))
for X in (Core.Callable,); s = ccall(:jl_membership_final_cell, Any, (Any, Any), Type, X); println(X, " intersects Type: ", typeintersect(X, Type), "  final cells ", ccall(:jl_membership_final_cells, Any, (Any, Any), X, Type))
 for m in Base._methods_by_ftype(s, -1, Base.get_world_counter()); println("   ", m.method, "  ", m.spec_types); end; end
