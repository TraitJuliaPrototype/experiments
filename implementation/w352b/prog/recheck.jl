# w352b (E-742): a failed member that passes later. A type used before its `@implement` fails and the library keeps no answer
# (traits §5.2); once declared, the next use asks again, and the library then really checks it. Its operation calls a function at
# the set on itself, which the check's inference resolves (its declared result Int). `recheck.jl <seq|par>`; par: 3 tasks
# call it in a loop meanwhile, and blocks are evaluated. Rule: raises before, 7 after, everywhere.
# Then finding 338 as it stands: a failed member whose method is fixed stays failed.
using TraitWorld
using RP: FW, run1
@trait Early begin
    eop(x::Early)::Int
end
help(x::Early) = 7
evia(x::Early) = eop(x)
const par = ARGS[1] == "par"
const stop = Threads.Atomic{Bool}(false); const after = Threads.Atomic{Int}(0); const odd = String[]; const lk = ReentrantLock()
sh(e) = first(replace(sprint(showerror, e), '\n' => ' '), 90)
bad = 0
for k in 1:(par ? 40 : 5)
    E = Symbol(:E, k); via = Symbol(:via, k)
    Core.eval(Main, :(struct $E{P} <: Early; x::P; end; eop(e::$E) = help(e); $via(x) = evia($E(x))))
    stop[] = false; after[] = 0
    ts = par ? [Threads.@spawn(begin
        x = Base.invokelatest(getglobal(Main, E), 1)
        while !stop[]
            a = after[]; r = try Base.invokelatest(evia, x) catch e; e end
            (a == 0 || r == 7) && (r == 7 || r isa Exception) || lock(() -> push!(odd, string(k, ": ", r isa Exception ? sh(r) : r)), lk)
            GC.safepoint()
        end
    end) for _ in 1:3] : Task[]
    b() = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1($via, 1); end))
    r1 = b(); r2 = b()
    k == 1 && println("recheck: before: ", r1, " | ", r2)
    Core.eval(Main, :(@implement Early $E{P} where {P}))
    n = 0; r3 = b(); while par && r3 != "7" && n < 50; n += 1; r3 = b(); end; after[] = 1; r4 = b(); stop[] = true; foreach(wait, ts)
    r5 = Base.invokelatest(evia, Base.invokelatest(getglobal(Main, E), 1)); rt = Base.return_types(getglobal(Main, via), (Int,))
    ok = startswith(r1, "raised") && startswith(r2, "raised") && r3 == "7" && r4 == "7" && r5 == 7 && rt == Any[Int]
    ok || (global bad += 1; bad < 4 && println("recheck: WRONG at ", k, ": ", (r1, r2, r3, r4, r5, rt)))
end
println("recheck: ", ARGS[1], ": wrong ", bad, ", other tasks' odd answers ", length(odd), isempty(odd) ? "" : "; first " * odd[1])
@trait Fix begin
    fop(x::Fix)::Int
end
struct FX{P}; x::P; end
fop(x::FX) = 1.5
@implement Fix FX{P} where {P}
fvia(x::Fix) = fop(x)
r = Any[run1(fvia, FX(1))]; push!(r, run1(fvia, FX(1)))
fop(x::FX) = 3
for _ in 1:2; push!(r, Base.invokelatest(run1, fvia, FX(1))); end
println("recheck: 338: ", join([first(x, 24) for x in r], " | "))
