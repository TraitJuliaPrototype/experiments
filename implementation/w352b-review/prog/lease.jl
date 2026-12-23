# w352b-review (E-810): the deadlock of hang.jl without any trait, for plain Julia: some tasks ask reflection for a function
# whose inference evaluates a new function (concrete evaluation: a first call, so a compile inside inference), others call
# the same functions. `lease.jl <T> <seconds> [calls]`, with `calls` no reflection (the control). From another thread's view: the main task only sleeps; a stall of 15 s ends it.
const T = parse(Int, ARGS[1]); const SECS = parse(Float64, ARGS[2]); const REFL = length(ARGS) < 3
Base.@assume_effects :foldable @noinline ev(::Val{k}) where {k} = (s = 0; for i in 1:k % 7; s += i; end; s)
@noinline mid(v::Val{k}) where {k} = ev(v) + ev(Val(k + 1))
use(v::Val{k}) where {k} = mid(v) + mid(Val(k + 1))
const n = Threads.Atomic{Int}(0); const t0 = time()
Base.return_types(use, (Val{0},)); use(Val(0))
work(t) = while time() - t0 < SECS
    k = n[] ÷ T + 1
    isodd(t) && REFL ? Base.return_types(use, (Val{k},)) : Base.invokelatest(use, Val(k))
    Threads.atomic_add!(n, 1)
end
ccall(:alarm, Cuint, (Cuint,), round(Int, SECS + 20))     # (a process that hangs ends by SIGALRM)
ts = [Threads.@spawn(work(t)) for t in 1:T]
foreach(wait, ts)
println("lease: ", T, " tasks on ", Threads.nthreads(), " threads: ends; ", n[], " steps"); flush(stdout)
