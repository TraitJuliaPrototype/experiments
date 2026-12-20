# w336 (open issue 337; E-687): when the method cache's entry that serves a vararg call left to dispatch at a failed member
# is made. The live entries of `va`'s method in the method cache (its typemap and its leaf cache), printed after each step.
#     julia --project=<TraitWorld> vacache.jl [vafw|vagw|nspw]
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
va(xs::Grow...) = gsz(xs[1])
nsp(@nospecialize(x::Grow)) = gsz(x)
vafw(n) = va(FW(n), GW(n))
vagw(n) = va(GW(n), FW(n))
nspw(n) = nsp(FW(n))
const W = (; vafw, vagw, nspw)
way = Symbol(get(ARGS, 1, "vafw"))
f = W[way]
const M = way === :nspw ? only(methods(nsp)) : only(methods(va))
function walk(g, x)
    if x isa Core.TypeMapEntry
        while x isa Core.TypeMapEntry
            g(x); x = x.next
        end
    elseif x isa Core.TypeMapLevel
        for k in fieldnames(Core.TypeMapLevel)
            isdefined(x, k) && walk(g, getfield(x, k))
        end
    elseif x isa GenericMemory
        for i in 1:length(x)
            isassigned(x, i) && walk(g, x[i])
        end
    end
end
function entries(tag)
    mc = Core.methodtable.cache
    out = String[]
    g(e) = (e.func isa Core.MethodInstance && e.func.def === M && e.max_world >= e.min_world) &&
        push!(out, string(e.sig, " [", Int(e.min_world), ":", e.max_world == typemax(UInt) ? "∞" : Int(e.max_world), "]"))
    walk(g, mc.cache)
    n = length(out)
    walk(g, mc.leafcache)
    for i in n+1:length(out); out[i] *= " (leaf)"; end
    println("vacache: ", way, ": ", tag, " (world ", Int(Base.get_world_counter()), "): ", isempty(out) ? "none" : join(out, " | "))
end
entries("start")
r = try repr(f(3)) catch e; "raised " * first(sprint(showerror, e), 60) end
println("vacache: ", way, ": first call ", r)
entries("after the first call")
r = try repr(f(3)) catch e; "raised " * first(sprint(showerror, e), 60) end
println("vacache: ", way, ": again ", r)
entries("after the second call")
