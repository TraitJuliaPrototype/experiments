# w352b-review (E-810): several tasks make first uses of new member types at once, no failing member: where the errors come
# from, and whether a right member stays refused. `conc.jl <T> <seconds>`
using RP
using RP: GW
const T = parse(Int, ARGS[1]); const SECS = parse(Float64, ARGS[2])
fs(x::RP.Grow, y) = 1
const ol = ReentrantLock(); const errs = Any[]; const n = Threads.Atomic{Int}(0)
fs(GW(0), 1)
const t0 = time()
work(t) = for i in 1:10^7
    time() - t0 > SECS && return
    x = GW(Val(t * 10^7 + i))
    try; Base.invokelatest(fs, x, 1) catch e; bt = catch_backtrace(); lock(() -> push!(errs, (e, bt, x)), ol) end
    Threads.atomic_add!(n, 1)
end
foreach(wait, [Threads.@spawn(work(t)) for t in 1:T])
still = count(e -> (try Base.invokelatest(fs, e[3], 1); false catch; true end), errs)
println("conc: ", T, " tasks: ", n[], " first uses, ", length(errs), " raised, ", still, " of them refused for good")
seen = Set{String}()
for (e, bt, x) in errs
    s = first(replace(sprint(showerror, e), '\n' => ' '), 90)
    fr = [string(f.func, " ", basename(string(f.file)), ":", f.line) for f in stacktrace(bt) if occursin("TraitWorld", string(f.file)) || occursin("implement", string(f.file)) || occursin("conc", string(f.file))]
    k = s * " @ " * join(first(fr, 4), " < "); k in seen || (push!(seen, k); length(seen) < 6 && println("conc:   ", k))
end
