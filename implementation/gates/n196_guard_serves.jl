# Gate (compiler §5.5; findings 368, 478): a wide entry's guard turns away the calls its method takes, and no other. Beside
# `s(x::Y, y)`, `s(@nospecialize(x::X), @nospecialize(y))` at a member of X alone: the method at Y could take the member
# once it joins Y, so it guards the entry, by its own signature, not by the member's type. The entry serves the calls (it
# served none: each call was a full lookup and left an entry more), the guard holds when the member joins, and a lookup
# that finds its entry made already gives the method cache's lock back (another task's call then waited for ever).
#     julia -t2 --project=<TraitWorld> n196_guard_serves.jl
# project: TraitWorld
using TraitWorld, Test
@trait X196; @trait Y196
struct M196 end; @implement X196 M196
struct B196 end; @implement X196 B196; @implement Y196 B196
s(@nospecialize(x::X196), @nospecialize(y)) = 1; s(x::Y196, y) = 2
u(@nospecialize(x::X196), @nospecialize(y)) = 1; u(x::Y196, y::Int) = 2
walk(g, x) = x isa Core.TypeMapEntry ? (while x isa Core.TypeMapEntry; g(x); x = x.next; end) :
    x isa Core.TypeMapLevel ? foreach(k -> isdefined(x, k) && walk(g, getfield(x, k)), fieldnames(Core.TypeMapLevel)) :
    x isa GenericMemory ? foreach(i -> isassigned(x, i) && walk(g, x[i]), 1:length(x)) : nothing
entries(f) = (n = Ref(0); walk(e -> (e.sig isa DataType && e.sig.parameters[1] === typeof(f) && (n[] += 1)), Core.methodtable.cache.cache); n[])
for i in 1:50
    @test Base.invokelatest(s, M196(), Val(i)) == 1
    @test Base.invokelatest(u, M196(), 1) == 1
end
@test entries(s) == 1
@test entries(u) <= 2
# another thread dispatches: the lock is free
@noinline fresh(@nospecialize(x)) = 7
t = Threads.@spawn Base.invokelatest(fresh, Val(:other))
@test timedwait(() -> istaskdone(t), 20) === :ok
@test_throws MethodError Base.invokelatest(s, B196(), 1)
@implement Y196 M196                            # now both methods take it, and neither is more specific
@test_throws MethodError Base.invokelatest(s, M196(), Val(1))
@test_throws MethodError Base.invokelatest(u, M196(), 1)
@test Base.invokelatest(u, M196(), 'c') == 1
println("n196_guard_serves: OK")
