# w352b-review (E-813): what a task that uses no member waits while K tasks make notes and first uses without end.
# `starve.jl <K> <N> <kind>`: N functions defined and called first, one after another. kind: first (passing first uses),
# refl (reflection that leaves notes of passing members), fail (failing first uses), idle.
using RP
using RP: GW, FW, nsp
const K = parse(Int, ARGS[1]); const N = parse(Int, ARGS[2]); const kind = ARGS[3]
fs(x::RP.Grow, y) = 1
@noinline cg(v::Val{k}) where {k} = nsp(GW((v, 1)))
const stop = Threads.Atomic{Bool}(false); const made = Threads.Atomic{Int}(0)
one(id) = kind == "first" ? Base.invokelatest(fs, GW(Val(id)), 1) : kind == "refl" ? Base.return_types(cg, (Val{id},)) :
          kind == "fail" ? (try Base.invokelatest(fs, FW(Val(id)), 1) catch end) : nothing
bg(t) = for i in 1:10^6; stop[] && return; one(t * 10^6 + i); Threads.atomic_add!(made, 1); GC.safepoint(); end
ts = kind == "idle" ? Task[] : [Threads.@spawn(bg(t)) for t in 1:K]; sleep(1)
times = Float64[]
for k in 1:N
    f = Core.eval(Main, :($(Symbol(:sv, k))(x) = (s = x; for i in 1:3; s += i * $k; end; s)))
    t0 = time_ns(); Base.invokelatest(f, k); push!(times, (time_ns() - t0) / 1e6)
end
stop[] = true; sort!(times)
println("starve: ", join(ARGS, " "), ": first call median ", round(times[cld(N, 2)]; digits = 2), " ms, 95 % ", round(times[cld(95N, 100)]; digits = 1), ", max ", round(times[end]; digits = 1), " ms; made meanwhile ", made[])
