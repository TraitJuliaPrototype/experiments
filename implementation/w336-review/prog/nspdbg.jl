# w336-review (E-694): which definition makes `nsp(@nospecialize(x::Grow))` at a failed member return 1.5 in
# variants.jl and raise in nested.jl. `julia nspdbg.jl <extras>`: `extras` a comma list of named, vg, pgrow, vecel, un, va, callers
# (each a part of variants.jl's definitions); then nspf at top level, with the live cache entries of nsp's method.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
const X = split(get(ARGS, 1, ""), ',')
if "named" in X
    @eval @trait Named begin
        nm(x::Named)::Int
    end
    @eval nm(w::FW) = 7
    @eval @implement Named FW{P} where {P}
end
if "vg" in X
    @eval struct VG{P} <: AbstractVector{Int}; end
    @eval Base.size(::VG) = (1,)
    @eval Base.getindex(::VG, i::Int) = 1
    @eval gsz(::VG) = 1.5
    @eval @implement Grow VG{P} where {P}
end
if "un" in X
    @eval un(x::Union{Grow, Main.Named}) = 1
end
if "vecel" in X
    @eval vecel(v::Vector{<:Grow}) = gsz(v[1])
end
if "gwfirst" in X                  # a passing member, and a function at the set that uses it, before nsp
    @eval struct GW0{P}; x::P; end
    @eval gsz(w::GW0) = 2
    @eval @implement Grow GW0{P} where {P}
end
if "pair" in X
    @eval pa(x::Pair{<:Grow, Int}) = gsz(x.first)
    @eval vecel(v::Vector{<:Grow}) = gsz(v[1])
    @eval struct UA; g::Vector{<:Grow}; end
end
nsp(@nospecialize(x::Grow)) = gsz(x)
nspf(n) = nsp(FW(n))
if "pgrow" in X
    @eval @trait PGrow{T} begin
        psz(x::PGrow{T})::T
    end
    @eval struct PF{T}; x::T; end
    @eval psz(w::PF) = 1.5
    @eval @implement PGrow{T} PF{T} where {T}
end
if "va" in X
    @eval va(xs::Grow...) = gsz(xs[1])
    @eval vl(xs::Grow...) = gsz(xs[end])
end
if "callers" in X
    @eval struct GW{P}; x::P; end
    @eval gsz(w::GW) = 2
    @eval @implement Grow GW{P} where {P}
    @eval nspg(n) = nsp(GW(n))
    @eval nspwide(n) = (nspg(n); Base.invokelatest(nsp, FW(n)))
    @eval function hotloop(n)
        xs = Any[GW(i) for i in 1:2]
        t(xs) = (s = 0; for x in xs; s += nsp(x)::Int; end; s)
        t(xs)
    end
end
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 40) end
const M = only(methods(nsp))
function walk(g, x)
    if x isa Core.TypeMapEntry
        while x isa Core.TypeMapEntry; g(x); x = x.next; end
    elseif x isa Core.TypeMapLevel
        for k in fieldnames(Core.TypeMapLevel); isdefined(x, k) && walk(g, getfield(x, k)); end
    elseif x isa GenericMemory
        for i in 1:length(x); isassigned(x, i) && walk(g, x[i]); end
    end
end
function entries()
    mc = Core.methodtable.cache; out = String[]
    g(e) = (e.func isa Core.MethodInstance && e.func.def === M && e.max_world >= e.min_world) && push!(out, string(e.sig))
    walk(g, mc.cache); n = length(out); walk(g, mc.leafcache)
    for i in n+1:length(out); out[i] *= " (leaf)"; end
    isempty(out) ? "none" : join(out, " | ")
end
e0 = entries(); r1 = run1(nspf, 3); e1 = entries(); r2 = run1(nspf, 3)
println("nspdbg: extras ", isempty(X[1]) ? "none" : join(X, ","), ": entries before ", e0, "; ", r1, "; entries after ", e1, "; again ", r2)
