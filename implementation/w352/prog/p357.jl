# w352 (finding 357): the cache entry of a method at a set with an argument Julia caches wider (`@nospecialize`). The
# invariant (compiler §10.4): no entry serves a member whose check has not passed; the entry is the call's own types at
# each of the set's positions. `FW{P}` fails its check at `Grow`; `GW{P}`, `GV{P}` pass. Calls by `invokelatest`, so that
# each reaches dispatch. Prints the live entries of each method and what each call returns.
#     julia --project=<TraitWorld> p357.jl
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
struct GV{P}; x::P; end
gsz(w::GV) = 2
@implement Grow GV{P} where {P}
fs(x::Grow, @nospecialize(y)) = 1                     # 357's case: a set's position and an unspecialized one
fs(x::Grow, y::Int) = 3                               # a second method: the wide entry needs Julia's guard
fv(v::Vector{<:Grow}, @nospecialize(y)) = 4           # a set below the top of a position
vs(x::Grow, ys...) = 5                                # a vararg tail no set types (the control: as Julia caches it)
fp(x, @nospecialize(y)) = 6                           # no set: plain dispatch (the control)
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
function entries(M)
    out = String[]
    g(e) = (e.func isa Core.MethodInstance && e.func.def === M && e.max_world >= e.min_world) && push!(out, string(e.sig))
    walk(g, Core.methodtable.cache.cache); walk(g, Core.methodtable.cache.leafcache)
    out
end
show_entries(M) = (e = entries(M); string(length(e), length(e) <= 3 ? " " * join(e, ", ") : ""))
const N = 200
vals = Any[Val(i) for i in 1:N]
mfs = only(filter(m -> m.sig.parameters[3] === Any, methods(fs).ms))
r = [Base.invokelatest(fs, GW(1), v) for v in vals]
println("p357: fs at GW over $N Val types: ", unique(r), "; entries of fs(::Grow, ::Any) ", show_entries(mfs))
println("p357: fs(GW, 5) ", Base.invokelatest(fs, GW(1), 5), " (the Int method); fs(GW, Val(1)) again ", Base.invokelatest(fs, GW(1), Val(1)))
println("p357: fs(FW, Val(1)) dynamic ", run1(() -> Base.invokelatest(fs, FW(1), Val(1))), "; again ", run1(() -> Base.invokelatest(fs, FW(1), Val(2))))
println("p357: fs(GV, Val(1)) dynamic ", run1(() -> Base.invokelatest(fs, GV(1), Val(1))), "; entries of fs(::Grow, ::Any) ", show_entries(mfs))
r = [Base.invokelatest(fv, [GW(1)], v) for v in vals]
println("p357: fv at Vector{GW} over $N Val types: ", unique(r), "; entries ", show_entries(only(methods(fv))),
        "; fv([FW]) dynamic ", run1(() -> Base.invokelatest(fv, [FW(1)], Val(3))))
r = [Base.invokelatest(vs, GW(1), v) for v in vals]
println("p357: vs at GW over $N Val types: ", unique(r), "; entries ", show_entries(only(methods(vs))), "; vs(FW) dynamic ", run1(() -> Base.invokelatest(vs, FW(1), Val(3))))
r = [Base.invokelatest(fp, GW(1), v) for v in vals]
println("p357: fp (no set) over $N Val types: ", unique(r), "; entries ", show_entries(only(methods(fp))))
