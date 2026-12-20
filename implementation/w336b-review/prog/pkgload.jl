# w336b-review (E-704): PkgD336 loaded from its image, then dynamic calls at the failed member, each statement at top
# level. The rule: FW's ImplementError; GW's 2.
using TraitWorld, PkgD336
const P = PkgD336
run1(f) = try repr(f()) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 60) end
function walk(g, x)
    if x isa Core.TypeMapEntry
        while x isa Core.TypeMapEntry; g(x); x = x.next; end
    elseif x isa Core.TypeMapLevel
        for k in fieldnames(Core.TypeMapLevel); isdefined(x, k) && walk(g, getfield(x, k)); end
    elseif x isa GenericMemory
        for i in 1:length(x); isassigned(x, i) && walk(g, x[i]); end
    end
end
entries(M) = (out = String[]; g(e) = (e.func isa Core.MethodInstance && e.func.def === M && e.max_world >= e.min_world) && push!(out, string(e.sig)); walk(g, Core.methodtable.cache.cache); walk(g, Core.methodtable.cache.leafcache); isempty(out) ? "none" : join(out, " | "))
println("pkgload: loaded from ", basename(something(Base.pkgorigins[Base.PkgId(P)].cachepath, "source")), "; entries of nsp ", entries(only(methods(P.nsp))), "; of va ", entries(only(methods(P.va))))
println("pkgload: nsp(FW) dynamic: ", run1(() -> Base.invokelatest(P.nsp, P.FW(3))))
println("pkgload: va(FW, GW) dynamic: ", run1(() -> Base.invokelatest(P.va, P.FW(3), P.GW(3))))
println("pkgload: nsp(GW) dynamic: ", run1(() -> Base.invokelatest(P.nsp, P.GW(3))), "; then nsp(FW): ", run1(() -> Base.invokelatest(P.nsp, P.FW(3))))
