# Gate n254, part 3: `check_bounds` of a small module beside another thread's compiles, the bounds engine compiled in.
#     JULIA_LOAD_PATH=@:<ne10/prefs-on>:@stdlib julia -t 3 --project=<TraitWorld> bounds.jl <seconds>
# `join1`, `join2`: right code, whose types only the build's join keeps (six types of a family); `wrong`: no method at one.
using TraitWorld
const B, CC = TraitWorld.Bounds, Core.Compiler
module Q
using TraitWorld
@trait_module
struct A{T}; x::T; end
s1(v::Union{Int,Float64,UInt8,Char,Int32,Nothing})::Int = v isa Int ? v + 1 : 0
s2(v::Union{Int,Float64,UInt8,Char,Int32})::Int = v isa Int ? v + 1 : 0
f(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
join1(i::Int)::Int = s1(f(i).x)
join2(i::Int)::Int = s1(f(i + 1).x) + s1(f(i).x)
wrong(i::Int)::Int = s2(f(i).x)
end
const MS = Method[only(methods(getglobal(Q, s))) for s in (:join1, :join2, :wrong)]
ask() = (B.reset!(); B.check_bounds(Q; ms = MS, root = Q))
answer(r) = join([string(v.method.name, " ", v.verdict, " ", length(v.faults)) for v in r.verdicts], ", ")
const FIRST = ask()
const ALONE = answer(FIRST)
foreach(v -> foreach(f -> println("    ", v.method.name, ": ", first(sprint(print, f.what), 200)), v.faults), FIRST.verdicts)
@noinline tiny(::Val{N}) where {N} = N + 1
Base.invokelatest(tiny, Val(1))
stop = Threads.Atomic{Bool}(false); made = Threads.Atomic{Int}(0)
ts = [Threads.@spawn(begin
        i = 1_000_000k
        while !stop[]
            Base.invokelatest(tiny, Val(i += 1)); Threads.atomic_add!(made, 1); GC.safepoint()
        end
    end) for k in 1:Threads.nthreads()-1]
t0 = time(); n = 0; seen = Dict{String,Int}()
while time() - t0 < parse(Float64, ARGS[1])
    global n += 1
    k = try answer(ask()) catch e; "raised " * first(sprint(showerror, e), 200) end
    seen[k] = get(seen, k, 0) + 1
end
stop[] = true; foreach(wait, ts)
busy = CC.closed_tables() !== CC.SESSION_TABLES
println("  alone: ", ALONE, "\n  $n checks, $(made[]) instances compiled beside them: ", sort(collect(seen)), "; in progress at the end: ", busy)
ok = startswith(ALONE, "join1 pass 0, join2 pass 0, wrong refused") && collect(keys(seen)) == [ALONE] && !busy && made[] > 100
println("bounds: ", ok ? "OK" : "FAILED"); exit(ok ? 0 : 1)
