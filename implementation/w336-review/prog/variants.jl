# w336-review (E-694): the review's variants of stage w336's ways, each in a process of its own (`julia variants.jl
# <way>`): what the call returns or raises, the library's answers. `FW{P}` a member of `Grow` whose `gsz` returns 1.5
# where `Int` is declared (its check fails), and of `Named`, whose check passes; `GW{P}` a member of `Grow` that passes;
# `PF{T}` a member of `PGrow{T}` that fails; `VG{P} <: AbstractVector{Int}` a member of `Grow` that fails. The rule
# (traits §5.10; compiler §10.4): a call whose match rests on a failed member's membership raises its ImplementError; a
# call whose match does not rest on it returns as in plain Julia.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
@trait Named begin
    nm(x::Named)::Int
end
@trait PGrow{T} begin
    psz(x::PGrow{T})::T
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
nm(w::FW) = 7
@implement Grow FW{P} where {P}
@implement Named FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
struct PF{T}; x::T; end
psz(w::PF) = 1.5
@implement PGrow{T} PF{T} where {T}
struct VG{P} <: AbstractVector{Int}; end
Base.size(::VG) = (1,)
Base.getindex(::VG, i::Int) = 1
gsz(::VG) = 1.5
@implement Grow VG{P} where {P}

say(xs...) = println("variants: ", xs...)
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 100) end
answer(T, X = Grow) = let r = get(TraitWorld._CHECKED, (T, X), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end

# question 1: composite positions
struct UA; g::Vector{<:Grow}; end                                         # a UnionAll in a field
uafield(n) = gsz(UA([FW(n)]).g[1])
ntf(nt::NamedTuple{(:a,), <:Tuple{Grow}}) = gsz(nt.a)                     # a member inside a NamedTuple
ntup(n) = ntf((a = FW(n),))
un(x::Union{Grow, Named}) = 1                                             # a Union of two sets; FW passes Named
twosets(n) = un(FW(n))
pv(v::Vector{<:PGrow{Int}}) = psz(v[1])                                   # a parametric member at a nested position
pnest(n) = pv([PF(n)])
kwv(v::Vector{<:Grow}; k = 0) = gsz(v[1]) + k                             # a kwcall
kwc(n) = kwv([FW(n)]; k = 1)
iv(v::Vector{<:Grow}) = gsz(v[1])                                         # a position reached through invoke
invnest(n) = invoke(iv, Tuple{Vector{<:Grow}}, [FW(n)])
invnestany(n) = invoke(iv, Tuple{Vector{<:Grow}}, Base.inferencebarrier([FW(n)]))
# question 2: shapes that may raise where the match uses no failed membership
uv2(x::Union{AbstractVector{T}, Grow}, y::Grow) where {T} = length(x) + gsz(y)
c197(n) = uv2(VG{Int}(), GW(n))                                           # C-197's remainder (the stage's)
uw2(x::Union{AbstractVector{Int}, Grow}, y::Grow) = length(x) + gsz(y)
c197ctl(n) = uw2(VG{Int}(), GW(n))                                        # the same with no type variable
vecel(v::Vector{<:Grow}) = gsz(v[1])
boxnest(n) = vecel(Dynamic{Grow}[Dynamic{Grow}(GW(n))])                   # a vector of boxes (kept forms) at the place
wrapnest(n) = vecel([compiled_for(GW(n))])                                # a vector of wrappers at the place
pa(x::Pair{<:Grow, Int}) = gsz(x.first)
pairw(n) = pa(GW(n) => 1)                                                 # a passing member at a parameter (control)
# question 4 and open issue 342: wide entries made by passing members, then an unchecked or failed member
va(xs::Grow...) = gsz(xs[1])
vl(xs::Grow...) = gsz(xs[end])
nsp(@nospecialize(x::Grow)) = gsz(x)
vagg(n) = va(GW(n), GW(n))                                                # inferred: caches the vararg's wide entry
vlgg(n) = vl(GW(n), GW(n))
nspg(n) = nsp(GW(n))
nspf(n) = nsp(FW(n))
vawide(n) = (vagg(n); Base.invokelatest(va, GW(n), FW(n)))                # then a dynamic call at FW, never inferred
vlwide(n) = (vlgg(n); Base.invokelatest(vl, GW(n), FW(n)))
nspwide(n) = (nspg(n); Base.invokelatest(nsp, FW(n)))
# the failure, then a passing dynamic call, then the failed member's dynamic call again
nspalt(n) = string(run1(nspf, n), " | ", run1(x -> Base.invokelatest(nsp, GW(x)), n), " | ", run1(x -> Base.invokelatest(nsp, FW(x)), n))
function hotloop(n)               # a hot loop of passing dynamic calls before and after failures (question 4)
    xs = Any[GW(i) for i in 1:200_000]
    t(xs) = (t0 = time_ns(); s = 0; for x in xs; s += nsp(x)::Int; end; (s, (time_ns() - t0) / length(xs)))   # dispatch at each x
    t(xs); a = t(xs)
    try nspf(n) catch end
    b = t(xs)
    fws = Any[FW(1)]
    t0 = time_ns(); for i in 1:2000; try Base.invokelatest(nsp, fws[1]) catch end; Base.invokelatest(nsp, xs[i]); end
    c = (time_ns() - t0) / 2000
    string("ns per passing call before a failure ", round(a[2]; digits = 1), "; after one ", round(b[2]; digits = 1),
           "; alternating with a failing call, ns per pair ", round(c; digits = 0))
end

const WAYS = (; uafield, ntup, twosets, pnest, kwc, invnest, invnestany, c197, c197ctl, boxnest, wrapnest, pairw,
               vawide, vlwide, nspwide)
way = Symbol(ARGS[1])
flat(c) = first(replace(string(c), '\n' => ' ', r"\s+" => ' '), 300)
function walk(g, x)
    if x isa Core.TypeMapEntry
        while x isa Core.TypeMapEntry; g(x); x = x.next; end
    elseif x isa Core.TypeMapLevel
        for k in fieldnames(Core.TypeMapLevel); isdefined(x, k) && walk(g, getfield(x, k)); end
    elseif x isa GenericMemory
        for i in 1:length(x); isassigned(x, i) && walk(g, x[i]); end
    end
end
function entries(M)               # the live method-cache entries of the method M, the leaf cache's marked
    mc = Core.methodtable.cache; out = String[]
    g(e) = (e.func isa Core.MethodInstance && e.func.def === M && e.max_world >= e.min_world) &&
        push!(out, string(e.sig, " [", Int(e.min_world), ":", e.max_world == typemax(UInt) ? "inf" : Int(e.max_world), "]"))
    walk(g, mc.cache); n = length(out); walk(g, mc.leafcache)
    for i in n+1:length(out); out[i] *= " (leaf)"; end
    isempty(out) ? "none" : join(out, " | ")
end
function entrymis(M)              # the instances the live entries of M serve, with their code's return
    mc = Core.methodtable.cache; out = String[]
    g(e) = (e.func isa Core.MethodInstance && e.func.def === M && e.max_world >= e.min_world) &&
        push!(out, string(e.sig, " -> ", e.func.specTypes, isdefined(e.func, :cache) ? string(" rettype ", e.func.cache.rettype, " owner ", e.func.cache.owner,
            "; worlds ", Int(e.func.cache.min_world), ":", e.func.cache.max_world == typemax(UInt) ? "inf" : Int(e.func.cache.max_world),
            "; native ", e.func.cache.specptr != C_NULL) : ""))
    walk(g, mc.cache); walk(g, mc.leafcache)
    join(out, " | ")
end
if way === :nspfirst              # nspalt's first part alone, at top level, with the code of nspf after it
    say("nspfirst: the entry's instances before ", entrymis(only(methods(nsp))))
    let mi = Base.specializations(only(methods(nsp))), ci = nothing
        for m in mi; m isa Core.MethodInstance && m.specTypes == Tuple{typeof(nsp), Grow} && isdefined(m, :cache) && (ci = m.cache); end
        ci === nothing || say("nspfirst: nsp(::Grow)'s cached code ", ci.inferred isa String ? flat(Base._uncompressed_ir(ci, ci.inferred)) : flat(ci.inferred))
    end
    say("nspfirst: entries before ", entries(only(methods(nsp))), " (world ", Int(Base.get_world_counter()), ")")
    if get(ENV, "W336R_INVOKE", "") == "1"   # the instance nsp(::Grow) itself, by invoke, before any call at FW
        say("nspfirst: invoke(nsp, Tuple{Grow}, FW(3)): ", run1(x -> invoke(nsp, Tuple{Grow}, FW(x)), 3), "; at GW: ", run1(x -> invoke(nsp, Tuple{Grow}, GW(x)), 3),
            "; code_typed(nsp, (Grow,)): ", flat(code_typed(nsp, (Grow,))[1]))
    end
    say("nspfirst: ", run1(nspf, 3), "; entries after ", entries(only(methods(nsp))), "; instances ", entrymis(only(methods(nsp))), "; again: ", run1(nspf, 3), "; FW at Grow: ", answer(FW{Int64}), "; nspf typed ", flat(code_typed(nspf, (Int,))[1]))
elseif way === :nspalt
    say("nspalt: ", nspalt(3), "; the answer at FW{Int64}: ", answer(FW{Int64}), "; nspf typed ", flat(code_typed(nspf, (Int,))[1]))
elseif way === :hotloop
    say("hotloop: ", hotloop(3))
elseif way === :c197env
    # the static parameters a match gives (stage w336's proposal for C-197): T at the call (VG{Int}, GW{Int})
    m = which(uv2, (VG{Int}, GW{Int}))
    for tt in (Tuple{typeof(uv2), VG{Int}, GW{Int}}, Tuple{typeof(uv2), GW{Int}, GW{Int}})
        r = ccall(:jl_type_intersection_with_env, Any, (Any, Any), tt, m.sig)::Core.SimpleVector
        say("c197env: ", tt, ": env ", r[2])
    end
else
    f = WAYS[way]
    say(way, ": (3): ", run1(f, 3), "; again: ", run1(f, 3), "; FW at Grow: ", answer(FW{Int64}), ", at Named: ",
        answer(FW{Int64}, Named), "; PF at PGrow: ", answer(PF{Int64}, PGrow), "; VG: ", answer(VG{Int64}), "; GW: ", answer(GW{Int64}))
end
