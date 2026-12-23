# Review of ftb, question (a): a check asked for in a session (`fully_typed`) while another thread compiles.
#     julia -t 3 --project=<TraitWorld> race_session.jl <seconds> <compile: 0|1>
# Thread A asks `fully_typed` of two entries again and again, each time a check made afresh:
# - `good`: a result of six types, which only a closed build's join keeps: fully typed;
# - `bad`: the same, and one branch holds a call at a value of type `Any`: not fully typed.
# The other threads compile new instances (`work(Val(i))`), as any program with tasks does; with compile = 0 they do not.
using TraitWorld
const TW, CC = TraitWorld, Core.Compiler
struct A{T}; x::T; end
@noinline f(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
@noinline s1(v::Int) = v + 1; @noinline s1(v::Float64) = 2; @noinline s1(v::UInt8) = 3
@noinline s1(v::Char) = 4; @noinline s1(v::Int32) = 5; @noinline s1(v::Nothing) = 6
const R = Ref{Any}(1)
@noinline s2(v) = s1(v); @noinline s2(v::Nothing) = identity(R[]) + 1
good(i::Int) = s1(f(i).x)
bad(i::Int) = s2(f(i).x)
@noinline work(::Val{N}) where {N} = (d = Dict{NTuple{N % 7 + 1,Int},Val{N}}(); d[ntuple(identity, Val(N % 7 + 1))] = Val(N); sum(length, keys(d)))
secs = parse(Float64, ARGS[1]); compile = ARGS[2] == "1"
ask(g) = (empty!(TW._CHECKS_KEPT); isfullytyped(fully_typed(g, (Int,))))
println("alone: good ", ask(good), ", bad ", ask(bad), "; the mode in progress after: ", typeof(CC.CLOSED_ACTIVE[]))
Base.invokelatest(work, Val(1))
stop = Threads.Atomic{Bool}(false); made = Threads.Atomic{Int}(0)
ts = compile ? [Threads.@spawn(begin
        i = 1_000_000k
        while !stop[]
            Base.invokelatest(work, Val(i += 1)); Threads.atomic_add!(made, 1)
            GC.safepoint()
        end
    end) for k in 1:Threads.nthreads()-1] : []
t0 = time(); n = 0; wronggood = 0; wrongbad = 0; stale = 0; raised = 0; firsterr = ""
while time() - t0 < secs
    global n += 1
    try
        ask(good) || (global wronggood += 1)
        ask(bad) && (global wrongbad += 1)
    catch e
        global raised += 1
        isempty(firsterr) && (global firsterr = first(sprint(showerror, e), 300))
    end
    CC.CLOSED_ACTIVE[] === nothing || (global stale += 1)
end
stop[] = true; foreach(wait, ts)
println("$n rounds of two checks, $(made[]) instances compiled beside them: `good` refused $wronggood times, `bad` accepted $wrongbad times, raised $raised ($firsterr)")
println("after a check a mode was in progress $stale times; at the end, every task done: ", typeof(CC.CLOSED_ACTIVE[]))
# what a mode left in progress does: a session's join of six types is Julia's, the family `A`
@noinline late(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
Base.invokelatest(late, 1)
println("a new method's result, compiled after it all: ", Base.infer_return_type(late, (Int,)))
