# Gate n254, part 2: `fully_typed` beside another thread's compiles (the review's race_accept.jl, short).
#     julia -t 3 --project=<TraitWorld> accept.jl <seconds>
# The entry stores members of a family at a place typed by the trait: the check learns them from the code it reads (members
# by use, compiler §7.6). One member's operation holds a call at a value of type `Any`: alone, the entry is refused for it.
using TraitWorld
const TW, CC = TraitWorld, Core.Compiler
@trait Shape begin
    area(s::Shape)::Float64
end
struct Box{T}; v::T; end
const R = Ref{Any}(1)
@noinline bad1(x) = identity(x) + 1
area(s::Box{T}) where {T} = Float64(sizeof(T))
area(s::Box{Char}) = (bad1(R[]); 1.0)
@implement Shape Box{T} where {T}
struct Bag; xs::Vector{Shape}; end
@noinline total(b::Bag) = (t = 0.0; for s in b.xs; t += area(s); end; t)
entry(i::Int) = total(Bag(Shape[Box(i), Box(0x04), Box('c'), Box(2.0)]))
@noinline tiny(::Val{N}) where {N} = N + 1
ask() = (empty!(TW._CHECKS_KEPT); fully_typed(entry, (Int,)))
answer(q) = string(isfullytyped(q), ", ", length(q.sites), " sites, ", length(q.refusals), " refusals")
const ALONE = answer(ask())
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
ok = ALONE == "false, 1 sites, 1 refusals" && collect(keys(seen)) == [ALONE] && !busy && made[] > 100
println("accept: ", ok ? "OK" : "FAILED"); exit(ok ? 0 : 1)
