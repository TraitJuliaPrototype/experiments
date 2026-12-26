# why.jl (finding 1038): is the solver's code for the common types in the package's image, and if so why is it not used?  Every code instance of some methods of
# the solver, before the first solve and after it: worlds, owner, from an image or not, and where the signatures of the two differ.
using OrdinaryDiffEqTsit5
const C = parentmodule(OrdinaryDiffEqTsit5.Tsit5) === OrdinaryDiffEqTsit5 ? OrdinaryDiffEqTsit5.OrdinaryDiffEqCore : parentmodule(OrdinaryDiffEqTsit5.Tsit5)
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing)
prob() = ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0))
cis(mi) = (r = Core.CodeInstance[]; isdefined(mi, :cache) || return r; c = mi.cache; while true; push!(r, c); isdefined(c, :next) || return r; c = c.next; end)
diffs(a, b, p = "") = a == b ? String[] : (a isa DataType && b isa DataType && a.name === b.name && length(a.parameters) == length(b.parameters)) ?
    reduce(vcat, [diffs(a.parameters[i], b.parameters[i], p * "/" * string(a.name.name) * "." * string(i)) for i in 1:length(a.parameters)]; init = String[]) : [p * ": " * first(string(a), 160) * "  |  " * first(string(b), 160)]
function show_all(tag)
    println("==== ", tag, ", world ", Base.get_world_counter())
    for f in (C.perform_step!, C.loopheader!, C._loopfooter!, C.solve!, C._savevalues!, C.handle_callbacks!, C._ode_initdt_iip), m in methods(f), mi in Base.specializations(m)
        mi === nothing && continue; occursin("Tsit5", string(mi.specTypes)) || f === C._ode_initdt_iip || continue
        for c in cis(mi); println(m.name, ":", m.line, " spec ", hash(mi.specTypes) % UInt16, " worlds ", c.min_world, "–", c.max_world == typemax(UInt) ? "now" : string(c.max_world), " owner ", c.owner, " inferred ", isdefined(c, :inferred) && c.inferred !== nothing, " code ", c.invoke != C_NULL, " rettype ", first(string(c.rettype), 40)); end
    end
end
show_all("before"); old = Dict(m => [mi.specTypes for mi in Base.specializations(m) if mi !== nothing] for f in (C.perform_step!, C.loopheader!, C.solve!, C._ode_initdt_iip) for m in methods(f))
Base.invokelatest(() -> solve(prob(), Tsit5(); reltol = 1e-8, abstol = 1e-8)); show_all("after")
for (m, o) in old, mi in Base.specializations(m); mi === nothing && continue; mi.specTypes in o && continue; println("NEW ", m.name, ":", m.line)
    for t in o; println("   against an old one: ", length(t.parameters) == length(mi.specTypes.parameters) ? join(first(diffs(t, mi.specTypes), 6), "\n        ") : "other arity"); end; end
