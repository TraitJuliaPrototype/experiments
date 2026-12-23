# w352-review (E-718): `METHOD_SIG_LATEST_ONLY` on the instance of a set's method. cache_method sets it from the match query at
# the entry's signature; the instance's own signature (Grow, Any) is wider where the narrowed entry is (GW, Any). A method
# more specific at GV exists; the image's code of RB calls at GV. Rule: 7, the more specific method. `bits.jl <warm|cold>`
using RP, RA
using RP: GW, GV, FW
RA.fsn(::GV, ::Any) = 7; RA.fsn2(::GV, ::Any) = 7                                   # more specific at GV, defined before the call and before RB loads
if ARGS[1] == "warm"
    for y in Any[1, "s", 'c']; Base.invokelatest(RA.fsn, GW(1), y); Base.invokelatest(RA.fsn2, GW(1), y); end
end
m = only(filter(m -> m.nospecialize != 0 && m.sig.parameters[2] === RP.Grow, methods(RA.fsn).ms))
for mi in Base.specializations(m); println("bits: ", ARGS[1], ": instance ", mi.specTypes, " bits ", mi.dispatch_status, "; methods at its signature ",
    length(Base._methods_by_ftype(mi.specTypes, -1, Base.get_world_counter()))); end
println("bits: method bits ", m.dispatch_status, " primary world ", m.primary_world)
using RB
ci(f, T) = (mi = Base.specialize_method(only(methods(f)), Tuple{typeof(f), T...}, Core.svec()); isdefined(mi, :cache) ? mi.cache : nothing)
for (f, T) in ((RB.use, ()), (RB.use2, ()), (RB.use3, (Base.RefValue{GV{Int}},)))
    c = ci(f, T); c === nothing ? println("bits: ", f, " no code in the image") : println("bits: ", f, " worlds ", (Int(c.min_world), c.max_world == typemax(UInt) ? "latest" : Int(c.max_world)), " edges ", c.edges)
end
for mi in Base.specializations(only(methods(RB.ni))); c = isdefined(mi, :cache) ? mi.cache : nothing
    c === nothing || println("bits: ni at ", mi.specTypes, " worlds ", (Int(c.min_world), c.max_world == typemax(UInt) ? "latest" : Int(c.max_world)), " edges ", c.edges); end
println("bits: ", ARGS[1], ": NI(GV) ", Base.invokelatest(RB.ni, GV(1), "y"), " (the rule: 7); NI(GW) ", Base.invokelatest(RB.ni, GW(1), "y"), " (1)")
println("bits: ", ARGS[1], ": use2 ", Base.invokelatest(RB.use2), " r3 ", Base.invokelatest(RB.r3), " (the rule: 7 7)")
println("bits: ", ARGS[1], ": RB.use() ", Base.invokelatest(RB.use), " (the rule: 7); direct ", RA.fsn(GV(1), "y"))
