# w336b-review (E-704, E-705): the cache invariant of stage w336b against the review's variants, each way in a process
# of its own (`julia [-t 4] invariant.jl <way>`). `FW{P}` a member of `Grow` whose `gsz` returns 1.5 where `Int` is
# declared (its check fails); `GW{P}`, `GV{P}`, `GU{P}` members that pass; `WQ{P} <: AbstractVector{Int}` a member of
# `PGrow{Float64}` whose check fails. The rule (traits §5.10; compiler §10.4): every call whose match rests on FW's
# membership raises its ImplementError, in any world, on any thread; a passing member's call returns 2.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
@trait PGrow{T} begin
    psz(x::PGrow{T})::T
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
struct GU{P}; x::P; end
ghelp(w) = 2
gsz(w::GU) = ghelp(w)
@implement Grow GU{P} where {P}
struct WQ{P} <: AbstractVector{Int}; end
Base.size(::WQ) = (1,)
Base.getindex(::WQ, i::Int) = 1
psz(::WQ) = 1
@implement PGrow{Float64} WQ{P} where {P}
nsp(@nospecialize(x::Grow)) = gsz(x)
va(xs::Grow...) = gsz(xs[1])
fs(x::Grow, @nospecialize(y)) = 1
vs(x::Grow, ys...) = 1
fp(x, @nospecialize(y)) = 1                       # the same with no set: plain dispatch
fs(x::Grow, y::Int) = 3; vs(x::Grow, y::Int) = 3; fp(x, y::Int) = 3   # a second method each: the loop's call dispatches
pv3(x::Union{AbstractVector{T}, PGrow{T}}) where {T} = T
@noinline loop(h, g, vals) = (t0 = time_ns(); s = 0; for v in vals; s += Base.inferencebarrier(h)(g, v)::Int; end; ((time_ns() - t0) / 1e6, s))   # a dynamic call each time

say(xs...) = println("invariant: ", xs...)
function walk(g, x)
    if x isa Core.TypeMapEntry
        while x isa Core.TypeMapEntry; g(x); x = x.next; end
    elseif x isa Core.TypeMapLevel
        for k in fieldnames(Core.TypeMapLevel); isdefined(x, k) && walk(g, getfield(x, k)); end
    elseif x isa GenericMemory
        for i in 1:length(x); isassigned(x, i) && walk(g, x[i]); end
    end
end
nentries(M) = (n = Ref(0); g(e) = (e.func isa Core.MethodInstance && e.func.def === M && e.max_world >= e.min_world) && (n[] += 1); walk(g, Core.methodtable.cache.cache); walk(g, Core.methodtable.cache.leafcache); n[])
run1(f) = try repr(f()) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 70) end
answer(T, X = Grow) = let r = get(TraitWorld._CHECKED, (T, X), missing); r === missing ? "none" : r === nothing ? "passed" : "failed" end
invf(n) = invoke(nsp, Tuple{Grow}, FW(n))
function w_invnsp()               # a @nospecialize method at a set reached through invoke: a passing member first
    say("invnsp: GW dynamic ", run1(() -> invoke(nsp, Tuple{Grow}, Base.inferencebarrier(GW(3)))),
        "; FW dynamic ", run1(() -> invoke(nsp, Tuple{Grow}, Base.inferencebarrier(FW(3)))),
        "; FW inferred ", run1(() -> invf(3)), "; again dynamic ", run1(() -> invoke(nsp, Tuple{Grow}, Base.inferencebarrier(FW(3)))))
end
function w_redef()                # passes, then its operation redefined (refused at once), then a method below it (found after)
    r1 = run1(() -> Base.invokelatest(nsp, GV(3))); r1b = run1(() -> Base.invokelatest(va, GV(3), GV(3)))
    e1 = run1(() -> (@eval Main gsz(w::GV) = 2.5; "defined"))
    r2 = run1(() -> Base.invokelatest(nsp, GV(3))); r2b = run1(() -> Base.invokelatest(va, GV(3), GV(3)))
    u1 = run1(() -> Base.invokelatest(nsp, GU(3)))
    e2 = run1(() -> (@eval Main ghelp(w::GU) = 2.5; "defined"))
    u2 = run1(() -> Base.invokelatest(nsp, GU(3))); u3 = run1(() -> Base.invokelatest(va, GU(3), GU(3)))
    say("redef: GV ", r1, ", va ", r1b, "; redefinition: ", e1, "; GV after ", r2, ", va ", r2b,
        " | GU ", u1, "; change below: ", e2, "; GU after ", u2, ", va ", u3, "; answers GV ", answer(GV{Int}), " GU ", answer(GU{Int}))
end
function w_threads()              # concurrent first calls: FW on two threads, GW on two, all dynamic
    res = Vector{Any}(undef, 4)
    ts = [Threads.@spawn(begin
              out = String[]
              for k in 1:200
                  x = isodd(t) ? FW(k) : GW(k)
                  push!(out, run1(() -> Base.invokelatest(nsp, x)))
                  push!(out, run1(() -> Base.invokelatest(va, x, GW(k))))
              end
              res[t] = out
          end) for t in 1:4]
    ok = timedwait(() -> all(istaskdone, ts), 120.0)
    tally(v) = (w = first.(v, 22); join(["$(k)×$(count(==(k), w))" for k in unique(w)], ", "))
    say("threads: ", Threads.nthreads(), " threads, ", ok, "; FW threads: ", tally(vcat(res[1], res[3])),
        "; GW threads: ", tally(vcat(res[2], res[4])), "; answer at FW ", answer(FW{Int}))
end
function w_pv3()                  # a static parameter only a failed membership binds
    say("pv3: pv3(WQ{Int}()) ", run1(() -> pv3(WQ{Int}())), "; dynamic ", run1(() -> Base.invokelatest(pv3, WQ{Int}())),
        "; the match's env ", (ccall(:jl_type_intersection_with_env, Any, (Any, Any), Tuple{typeof(pv3), WQ{Int}}, only(methods(pv3)).sig)::Core.SimpleVector)[2],
        "; answer at WQ{Int64} (PGrow) ", answer(WQ{Int}, PGrow))
end
function w_cost()                 # E-705: dispatch at a set's method that Julia caches wider, against plain; a failed member's loop
    vals = Any[Val(i) for i in 1:4000]; g = GW(1); f = FW(1)
    a1 = loop(fs, g, vals); b1 = loop(fs, g, vals)
    a2 = loop(vs, g, vals); b2 = loop(vs, g, vals)
    a3 = loop(fp, g, vals); b3 = loop(fp, g, vals)
    xs = Any[f for i in 1:2000]
    t0 = time_ns(); for x in xs; try nsp(x) catch end; end; tf = (time_ns() - t0) / 2000
    say("cost: fs(::Grow, @nospecialize y) first ", round(a1[1]; digits = 2), " ms, again ", round(b1[1]; digits = 2),
        " ms; vs(::Grow, ys...) first ", round(a2[1]; digits = 2), ", again ", round(b2[1]; digits = 2),
        "; fp(x, @nospecialize y) (no set) first ", round(a3[1]; digits = 2), ", again ", round(b3[1]; digits = 2),
        " (4000 Val types); a failed member's call in a loop ", round(tf; digits = 0), " ns per call; live entries: fs ",
        nentries(only(filter(m -> m.sig.parameters[3] === Any, methods(fs).ms))), ", vs ", nentries(only(filter(m -> m.isva, methods(vs).ms))),
        ", fp ", nentries(only(filter(m -> m.sig.parameters[3] === Any, methods(fp).ms))))
end
Base.invokelatest(getfield(Main, Symbol("w_", ARGS[1])))
