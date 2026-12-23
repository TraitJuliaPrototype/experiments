# w352b-review (E-810): does a task that waits for the queue ever wait for ever? `hang.jl <T> <seconds> <kinds>`: T tasks
# (more than threads, too), each doing one kind in turn for that time, each step with new member types; the main task stops
# them and waits 20 s for all. Kinds, by letter:
#   p a passing first use            f a failing first use             a a failed member asked again
#   r reflection leaves notes, then a constant's code is called        z a first use in a finalizer (passing and failing)
#   s a passing first use whose check sleeps (a generated function in the operation's code yields nothing; the hook sleeps)
#   d a member declared after its failure, then used                   b a top-level block with a failing use
#   c a plain function defined and called (no member)
# Rule: every task ends; a failing member's use never gives a value.
using RP
using RP: FW, GW, nsp, run1
using TraitWorld
const T = parse(Int, ARGS[1]); const SECS = parse(Float64, ARGS[2]); const KINDS = collect(ARGS[3])
fs(x::RP.Grow, y) = 1
@trait Early begin
    eop(x::Early)::Int
end
via(x::Early) = eop(x)
@noinline cst(v::Val{k}) where {k} = nsp(FW((v, 1)))
fresh(::Val{k}) where {k} = k + 1
const slow = Threads.Atomic{Int}(0)
if 's' in KINDS
    const orig = TraitWorld._member_hook
    hook(@nospecialize(T), @nospecialize(X)) = (T <: GW && T.parameters[1] <: Tuple{Val, Symbol} && (Threads.atomic_add!(slow, 1); sleep(0.005)); orig(T, X))
    ccall(:jl_set_member_hook, Cvoid, (Any,), hook)
end
mutable struct Fin; k::Int; end
const stop = Threads.Atomic{Bool}(false); const LOAD = length(ARGS) > 3   # a 4th argument: packages are loaded meanwhile
const race = Threads.Atomic{Int}(0)      # errors of the library's unlocked records (finding 460)
const wrong = Threads.Atomic{Int}(0)
const steps = [Threads.Atomic{Int}(0) for _ in 1:T]
const odd = String[]; const ol = ReentrantLock()
note(s) = lock(() -> length(odd) < 6 && push!(odd, s), ol)
must(f, what) = try r = f(); Threads.atomic_add!(wrong, 1); note(what * " gave " * repr(r)) catch e; e isa RP.TraitWorld.ImplementError || note(what * " raised " * first(replace(sprint(showerror, e), '\n' => ' '), 120)) end
il(f, a...) = Base.invokelatest(f, a...)
function step(c, id)
    if c == 'p'; il(fs, GW(Val(id)), 1)
    elseif c == 's'; il(fs, GW((Val(id), :s)), 1)
    elseif c == 'f'; must(() -> il(fs, FW(Val(id)), 1), "f")
    elseif c == 'a'; must(() -> il(fs, FW(1), 1), "a")
    elseif c == 'r'; Base.return_types(cst, (Val{id},)); must(() -> il(cst, Val(id)), "r")
    elseif c == 'z'
        x = Fin(id); finalizer(x -> (try fs(GW((Val(x.k), "z")), 1); fs(FW((Val(x.k), "z")), 1); catch end; nothing), x); finalize(x)
    elseif c == 'd'
        E = Symbol(:E, id)
        Core.eval(Main, quote; struct $E{P} <: Early; x::P; end; eop(e::$E) = 7; end)
        x = il(getglobal(Main, E), 1); must(() -> il(via, x), "d")
        Core.eval(Main, :(@implement Early $E{P} where {P})); r = il(via, x); r == 7 || note("d after gave $r")
    elseif c == 'b'; must(() -> Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; nsp(FW((Val($id), "b"))); end)), "b")
    elseif c == 'c'; f = Core.eval(Main, :($(Symbol(:pl, id))(x) = x + $id)); il(f, 1) == id + 1 || note("c")
    end
end
work(t) = (n = 0; while !stop[]; n += 1; try step(KINDS[mod1(t + n, length(KINDS))], 100000 * t + n) catch e; Threads.atomic_add!(race, 1); (e isa ConcurrencyViolationError || e isa BoundsError || e isa AssertionError) || note("task: " * first(sprint(showerror, e), 200)); end; steps[t][] = n; GC.safepoint(); yield(); end)
try; il(fs, FW(1), 1); catch; end
ts = [Threads.@spawn(try work(t) catch e; note("task: " * first(sprint(showerror, e), 200)) end) for t in 1:T]
last = zeros(Int, T); stall = zeros(Int, T); worst = 0
t0 = time(); LOAD && (sleep(0.3); (@eval using RQ); sleep(0.3); (@eval using RA); sleep(0.3); (@eval using RB); println("hang: loads done in ", round(time() - t0; digits = 1), " s"))
while time() - t0 < SECS
    sleep(0.5)
    for t in 1:T; s = steps[t][]; stall[t] = s == last[t] ? stall[t] + 1 : 0; last[t] = s; end
    global worst = max(worst, maximum(stall))
end
stop[] = true
r = timedwait(() -> all(istaskdone, ts), 20.0; pollint = 0.1)
println("hang: ", join(ARGS, " "), " on ", Threads.nthreads(), " threads: ", r === :ok ? "every task ends" : "DOES NOT END: $(count(!istaskdone, ts)) of $T tasks", "; steps ", sum(x -> x[], steps),
        ", fewest ", minimum(x -> x[], steps), ", longest standstill ", worst / 2, " s; the library's race raised ", race[], "; wrong ", wrong[], isempty(odd) ? "" : "; " * join(odd, " ; ")); flush(stdout)
r === :ok || ccall(:_exit, Cvoid, (Cint,), 3)
