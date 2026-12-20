# w336b (E-698): the cases of the cache invariant (open issues 342, 347; compiler C-198), C-197's remainder and the rule
# of open issue 348, each way in a process of its own: `julia --project=<TraitWorld> cases.jl <way>`. Each way's
# statements run at top level, one by one, as in the REPL (no loop: no top-level thunk is compiled).
# `FW{P}` a member of `Grow` whose `gsz` returns 1.5 where `::Int` is declared (its check fails), and of `Named`, whose
# check passes; `GW{P}` a member of `Grow` that passes; `BW` fails both; `VG{P} <: AbstractVector{Int}` a member of
# `Grow` that fails; `VP <: AbstractVector{Int}` a member of `PGrow{Float64}` that fails.
# The rules (traits §5.10; compiler §10.4): a call whose match rests on a failed member's membership raises its
# ImplementError; no cache entry serves a member whose check has not passed; a match through a Union of sets rests on any
# one member of the Union that holds with no failed membership; below a Union, the match uses no membership where the
# call's type falls under a member that holds no set, with the match's static parameters, free ones at their bounds.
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
struct BW{P}; end
gsz(::BW) = 1.5
nm(::BW) = 1.5
@implement Grow BW{P} where {P}
@implement Named BW{P} where {P}
struct VG{P} <: AbstractVector{Int}; end
Base.size(::VG) = (1,)
Base.getindex(::VG, i::Int) = 1
gsz(::VG) = 1.5
@implement Grow VG{P} where {P}
struct VP{P} <: AbstractVector{Int}; end
Base.size(::VP) = (1,)
Base.getindex(::VP, i::Int) = 1
psz(::VP) = "no"
@implement PGrow{Float64} VP{P} where {P}

run1(f) = try repr(f()) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 100) end
answer(T, X = Grow) = let r = get(TraitWorld._CHECKED, (T, X), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
say(xs...) = println("cases: ", xs...)
function walkc(g, x)
    if x isa Core.TypeMapEntry
        while x isa Core.TypeMapEntry; g(x); x = x.next; end
    elseif x isa Core.TypeMapLevel
        for k in fieldnames(Core.TypeMapLevel); isdefined(x, k) && walkc(g, getfield(x, k)); end
    elseif x isa GenericMemory
        for i in 1:length(x); isassigned(x, i) && walkc(g, x[i]); end
    end
end
function entries(f)               # the live method-cache entries of f's methods
    ms = Set(methods(f)); mc = Core.methodtable.cache; out = String[]
    g(e) = (e.func isa Core.MethodInstance && e.func.def in ms && e.max_world >= e.min_world) && push!(out, string(e.sig))
    walkc(g, mc.cache); walkc(g, mc.leafcache)
    isempty(out) ? "none" : join(unique(out), " | ")
end

# 342: a call made by dispatch after reflection inferred it (the entry reflection's matching makes)
tv(x::T) where {T <: Grow} = gsz(x)
vecel(v::Vector{<:Grow}) = gsz(v[1])
# 347 and C-198: a @nospecialize argument at a set (Julia's compileable signature is Tuple{typeof(nsp), Grow})
nsp(@nospecialize(x::Grow)) = gsz(x)
nspg(n) = nsp(GW(n))
nspf(n) = nsp(FW(n))
va(xs::Grow...) = gsz(xs[1])
vagg(n) = va(GW(n), GW(n))
# the box's constructor at a member: inferred at a passing member, then made dynamically at a failed one
boxg(n) = Dynamic{Grow}(GW(n))
# C-197's remainder: a Union member with a type variable of the signature
uv2(x::Union{AbstractVector{T}, Grow}, y::Grow) where {T} = length(x) + gsz(y)
uw2(x::Union{AbstractVector{Int}, Grow}, y::Grow) = length(x) + gsz(y)
uv3(x::Union{AbstractVector{T}, Grow}, y::Vector{T}) where {T} = length(x) + length(y)   # T bound by y
pv2(x::Union{AbstractVector{T}, PGrow{T}}) where {T} = length(x)                          # T only in the Union
# 348: a Union of two sets
un(x::Union{Grow, Named}) = 1
unv(v::Vector{<:Union{Grow, Named}}) = 2
c197(n) = uv2(VG{Int}(), GW(n))
c197ctl(n) = uw2(VG{Int}(), GW(n))
uvbound(n) = uv3(VG{Int}(), [1.0])
uvboundok(n) = uv3(VG{Int}(), [1])
uvlocal(n) = pv2(VP{Int}())
twosets(n) = un(FW(n))
twosetsnest(n) = unv([FW(n)])
twosetsfail(n) = un(BW{Int}())

way = ARGS[1]
# reflection, then the call made by dispatch (342; invokelatest: the closure run1 is given is not inferred through it)
way == "ct342" && (code_typed(tv, (FW{Int},)); say("ct342: tv(FW(3)) dynamic ", run1(() -> Base.invokelatest(tv, FW(3))), "; again ", run1(() -> Base.invokelatest(tv, FW(3))), "; FW at Grow ", answer(FW{Int64})))
way == "which342" && (which(tv, (FW{Int},)); say("which342: tv(FW(3)) ", run1(() -> Base.invokelatest(tv, FW(3))), "; again ", run1(() -> Base.invokelatest(tv, FW(3))), "; FW at Grow ", answer(FW{Int64})))
way == "rt342" && (Base.return_types(tv, (FW{Int},)); say("rt342: tv(FW(3)) ", run1(() -> Base.invokelatest(tv, FW(3))), "; again ", run1(() -> Base.invokelatest(tv, FW(3))), "; FW at Grow ", answer(FW{Int64})))
way == "pc342" && (precompile(tv, (FW{Int},)); say("pc342: tv(FW(3)) ", run1(() -> Base.invokelatest(tv, FW(3))), "; again ", run1(() -> Base.invokelatest(tv, FW(3))), "; FW at Grow ", answer(FW{Int64})))
way == "ctnest342" && (code_typed(vecel, (Vector{FW{Int}},)); say("ctnest342: vecel([FW(3)]) ", run1(() -> Base.invokelatest(vecel, [FW(3)])), "; again ", run1(() -> Base.invokelatest(vecel, [FW(3)])), "; FW at Grow ", answer(FW{Int64})))
way == "ctnsp342" && (code_typed(nsp, (FW{Int},)); say("ctnsp342: entries after code_typed ", entries(nsp), "; nsp(FW(3)) ", run1(() -> Base.invokelatest(nsp, FW(3))), "; again ", run1(() -> Base.invokelatest(nsp, FW(3))), "; FW at Grow ", answer(FW{Int64})))
# a passing member's call first: the entry it makes, then the failed member's dynamic call (C-198)
way == "nspwide" && (say("nspwide: nspg ", run1(() -> nspg(3)), "; entries ", entries(nsp), "; nsp(FW(3)) dynamic ", run1(() -> Base.invokelatest(nsp, FW(3))), "; again ", run1(() -> Base.invokelatest(nsp, FW(3))), "; FW at Grow ", answer(FW{Int64})))
way == "nspalt" && (say("nspalt: nspf ", run1(() -> nspf(3)), "; nsp(GW(3)) dynamic ", run1(() -> Base.invokelatest(nsp, GW(3))), "; entries ", entries(nsp), "; nsp(FW(3)) dynamic ", run1(() -> Base.invokelatest(nsp, FW(3))), "; FW at Grow ", answer(FW{Int64})))
way == "vawide" && (say("vawide: vagg ", run1(() -> vagg(3)), "; entries ", entries(va), "; va(GW, FW) dynamic ", run1(() -> Base.invokelatest(va, GW(3), FW(3))), "; FW at Grow ", answer(FW{Int64})))
way == "boxwide" && (say("boxwide: boxg ", run1(() -> boxg(3)), "; Dynamic{Grow}(FW(3)) dynamic ", run1(() -> Base.invokelatest(Dynamic{Grow}, FW(3))), "; again ", run1(() -> Base.invokelatest(Dynamic{Grow}, FW(3))), "; FW at Grow ", answer(FW{Int64})))
# C-197's remainder and 348: these return
case(w, f) = say(w, ": (3) ", run1(() -> f(3)), "; again ", run1(() -> f(3)), "; dynamic ", run1(() -> Base.invokelatest(f, 3)),
    "; VG ", answer(VG{Int64}), "; VP ", answer(VP{Int64}, PGrow), "; FW at Grow ", answer(FW{Int64}), ", at Named ", answer(FW{Int64}, Named),
    "; BW ", answer(BW{Int64}), ", at Named ", answer(BW{Int64}, Named), "; GW ", answer(GW{Int64}))
way == "c197" && case(way, c197)
way == "c197ctl" && case(way, c197ctl)
way == "uvbound" && case(way, uvbound)
way == "uvboundok" && case(way, uvboundok)
way == "uvlocal" && case(way, uvlocal)
way == "twosets" && case(way, twosets)
way == "twosetsnest" && case(way, twosetsnest)
way == "twosetsfail" && case(way, twosetsfail)
way == "twosetsdyn" && say("twosetsdyn: un(FW(3)) dynamic ", run1(() -> Base.invokelatest(un, FW(3))), "; again ", run1(() -> Base.invokelatest(un, FW(3))), "; inferred ", run1(() -> twosets(3)), "; FW at Grow ", answer(FW{Int64}), ", at Named ", answer(FW{Int64}, Named))
way == "uvlocaldyn" && say("uvlocaldyn: pv2(VP{Int}()) dynamic ", run1(() -> Base.invokelatest(pv2, VP{Int}())), "; VP ", answer(VP{Int64}, PGrow))
# the controls: a passing member through every way
way == "good" && (code_typed(tv, (GW{Int},)); say("good: tv ", run1(() -> tv(GW(3))), "; nspg ", run1(() -> nspg(3)), "; nsp dynamic ", run1(() -> Base.invokelatest(nsp, GW(3))),
    "; va ", run1(() -> vagg(3)), "; box ", run1(() -> boxg(3) isa Dynamic{Grow}), "; un ", run1(() -> un(GW(3))), "; unv ", run1(() -> unv([GW(3)])),
    "; entries of nsp ", entries(nsp), "; GW ", answer(GW{Int64})))
