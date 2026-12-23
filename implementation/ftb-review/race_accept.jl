# Review of ftb, question (a): can a check beside another thread's compiles accept what it refuses alone?
#     julia -t 3 --project=<TraitWorld> race_accept.jl <seconds> <compile: 0|1> [tiny]   (tiny: instances that take little to infer)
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
@noinline work(::Val{N}) where {N} = (d = Dict{NTuple{N % 7 + 1,Int},Val{N}}(); d[ntuple(identity, Val(N % 7 + 1))] = Val(N); sum(length, keys(d)))
@noinline tiny(::Val{N}) where {N} = N + 1
const W = get(ARGS, 3, "") == "tiny" ? tiny : work
secs = parse(Float64, ARGS[1]); compile = ARGS[2] == "1"
ask() = (empty!(TW._CHECKS_KEPT); fully_typed(entry, (Int,)))
r = ask()
println("alone: ", isfullytyped(r), ", ", length(r.sites), " sites, ", length(r.refusals), " refusals: ", first(join(r.refusals, "; "), 200))
Base.invokelatest(W, Val(1))
stop = Threads.Atomic{Bool}(false); made = Threads.Atomic{Int}(0)
ts = compile ? [Threads.@spawn(begin
        i = 1_000_000k
        while !stop[]
            Base.invokelatest(W, Val(i += 1)); Threads.atomic_add!(made, 1); GC.safepoint()
        end
    end) for k in 1:Threads.nthreads()-1] : []
t0 = time(); n = 0; accepted = 0; seen = Dict{String,Int}(); raised = 0; msg = ""
while time() - t0 < secs
    global n += 1
    try
        q = ask()
        isfullytyped(q) && (global accepted += 1)
        k = string(length(q.sites), " sites, ", length(q.refusals), " refusals"); seen[k] = get(seen, k, 0) + 1
    catch e
        global raised += 1; isempty(msg) && (global msg = first(sprint(showerror, e), 300))
    end
end
stop[] = true; foreach(wait, ts)
println("$n checks, $(made[]) instances compiled beside them: accepted $accepted times, raised $raised ($msg); answers: ", sort(collect(seen)))
println("in progress at the end: ", typeof(CC.CLOSED_ACTIVE[]))
