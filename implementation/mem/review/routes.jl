# routes.jl <directory> <seed> <programs a file> <files>: the review's random programs. A value of a family's member goes through two to four routes, each by a place that keeps
# no type or by a way of its own (none is one of ../escape.jl's or ../widen.jl's), and is read at the set. ONE=1: a file for each route alone
using Random
const HEAD = replace(read(joinpath(@__DIR__, "head.jl"), String), r"^#.*\n"m => "", "using TraitWorld\n" => "", "sizeof(T)" => "kind(T)") * raw"""
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2
"""
const ROUTES = [
    :loadvec => "(v = Any[1, x]; GC.@preserve v unsafe_load(pointer(v), 2))",
    :loadslot => "(s = Slot(x, 1); GC.@preserve s unsafe_load(Ptr{Any}(pointer_from_objref(s))))",
    :nth => "(s = Slot(1, x); ccall(:jl_get_nth_field, Any, (Any, Csize_t), s, 1))",
    :gensplat => "((y for y in Any[n, x])...,)[2]",
    :upsilon => "(y = nothing; try; y = x; mayfail(n); y = n; catch; end; y)",
    :excstack => "(try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)",
    :taskfail => "(HOLD[] = x; t = Task(() -> throw(Bad(HOLD[]))); schedule(t); try; fetch(t); catch e; ((e::TaskFailedException).task.result::Bad).v; end)",
    :recstore => "(s = Slot(1, 2); deep(s, x, 3); s.b)",
    :recres => "deepr(x, 2)",
    :immdict => "(d = Base.ImmutableDict{Symbol,Any}(:a, n); Base.ImmutableDict{Symbol,Any}(d, :b, x)[:b])",
    :stateful => "(s = Iterators.Stateful(Any[n, x]); popfirst!(s); popfirst!(s))",
    :atomicmem => "(m = AtomicMemory{Any}(undef, 1); (@atomic m[1] = x); (@atomic m[1]))",
    :atomicswap => "(s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))",
    :modify => "(s = Atom(Bad(x)); (@atomic s.a (((o, y) -> (o::Bad).v)) n); (@atomic s.a))",
    :replace => "(s = Atom(n); r = (@atomicreplace s.a n => x); (@atomic s.a))",
    :copyto => "(w = Vector{Any}(undef, 2); copyto!(w, 1, Any[x, n], 1, 2); w[1])",
    :copyset => "(w = Vector{Animal}(undef, 1); copyto!(w, Any[x]); w[1])",
    :channel0 => "(c = Channel{Any}(0); t = @async put!(c, HOLD[]); HOLD[] = x; take!(c))",
    :notify => "(r = Slot(1, 1); c = Condition(); t = @async (r.a = wait(c)); yield(); notify(c, x); wait(t); r.a)",
    :names => "(s = Slot(1, 2); k = n > 5 ? :a : :b; setproperty!(s, k, x); getproperty(s, k))",
    :index => "(t = (n, x, 2.0); getfield(t, n > 90 ? 3 : 2))",
    :keys => "(d = IdDict{Any,Int}(); d[x] = 1; first(keys(d)))",
    :union => "Maybe(x::Animal).a",
    :unionmem => "(v = Vector{Union{Int,Animal}}(undef, 2); v[1] = n; v[2] = x::Animal; v[2])",
    :convert => "Conv(convert(Animal, Bad(x))).a",
    :boxvar => "(y = nothing; f = z -> (y = z; n); f(x); y)",
    :foldl => "foldl((a, b) -> b, Any[n, x]; init = nothing)",
    :foldr => "mapreduce(y -> (y,), (a, b) -> b, Any[n, x])[1]",
    :something => "something(nothing, Some{Any}(x))",
    :global => "(global LAST = x; LAST)",
    :pushpop => "(push!(BAG, x); pop!(BAG))",
    :insert => "(v = Any[n, n]; insert!(v, 2, x); deleteat!(v, 1); v[1])",
    :append => "(v = Any[n]; append!(v, Any[x]); v[end])",
    :invoke => "(push!(BAG, n); invoke(other, Tuple{Any,Int}, x, n); pop!(BAG))",
    :opaque => "(f = Base.Experimental.@opaque (y::Any) -> y; f(x))",
    :memcopy => "(m = Memory{Any}(undef, 2); m[1] = x; copy(m)[1])",
    :view => "view(Any[n, x], 2:2)[1]",
    :zip => "(r = nothing; for (i, y) in zip(1:2, Any[n, x]); r = y; end; r)",
    :enumerate => "(r = nothing; for (i, y) in enumerate(Any[n, x]); i == 2 && (r = y); end; r)",
    :dictpair => "(d = Dict{Int,Any}(); d[1] = x; r = nothing; for (k, v) in d; r = v; end; r)",
    :getdef => "get(Dict{Int,Any}(), n, x)",
    :getbang => "get!(() -> x, Dict{Int,Any}(), n)",
    :while_ => "(y = n; i = 0; z = nothing; while i < 3; z = y; y = x; i += 1; end; z)",
    :finally_ => "(r = Slot(1, 1); try; r.a = 1; finally; r.a = x; end; r.a)",
    :nested => "(r = Any[Any[Any[x]]]; ((r[1]::Vector{Any})[1]::Vector{Any})[1])",
    :atexc => "(e = try; (1::Int + (x::Any)::Int); catch err; err; end; (e::TypeError).got)",
    :keyerr => "(e = try; Dict{Any,Int}()[Bad(x)]; catch err; err; end; ((e::KeyError).key::Bad).v)",
    :meth => "(e = try; mayfail(x); catch err; err; end; (e::MethodError).args[1])",
    :finalobj => "(s = Slot(x, 1); finalizer(q -> (HOLD[] = q.a; nothing), s); finalize(s); HOLD[])",
    :weak => "(s = Slot(x, 1); w = WeakRef(s); GC.@preserve s (w.value::Slot).a)",
    :tls => "(task_local_storage(:k, x); task_local_storage(:k))",
]
const SOURCES = ["Pet(n)", "Pet(Int8(n))", "Cat(n, 1.0)", "Pet{Any}(n)", "Cat{Union{Int,Nothing}}(n, 2.0)", "(n > 5 ? Dog(n) : Pet((n, n)))", "Pet('a')", "Cat(1.5, 3.0)", "Dog(Int8(1))", "forget(Pet(Int16(n)))"]
const SINKS = ["both(x)", "(s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)", "(a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))", "loud(x::Animal)", "(HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))"]
const SIGS = ["@nospecialize(x)", "x", "@nospecialize(x)", "x::Any"]
function program(io, name, rng, chain)
    println(io, "module $name\nusing TraitWorld\n", HEAD)
    for (i, r) in enumerate(chain); println(io, "@noinline r$i(", rand(rng, SIGS), ", n::Int) = ", ROUTES[r].second); end
    println(io, "@noinline sink(@nospecialize(x), n::Int)::Int = ", rand(rng, SINKS))
    src = rand(rng, SOURCES)
    println(io, "run_(n::Int)::Int = (x = $src; ", join(("x = r$i(x, n); " for i in eachindex(chain))), "sink(x, n))\nrun(args::Vector{String}) = println(Core.stdout, run_(length(args)))\nend")
end
function write_file(path, programs)
    open(path, "w") do io
        for (i, (rng, chain)) in enumerate(programs); println(io, "# ", join((ROUTES[r].first for r in chain), " ")); program(io, "G$i", rng, chain); end
        println(io, "function (@main)(args::Vector{String})")
        for i in eachindex(programs); println(io, "    println(Core.stdout, \"G$i\"); try; G$i.run(args); catch; println(Core.stdout, \"RAISED\"); end"); end
        println(io, "    return 0\nend")
    end
end
dir, seed = ARGS[1], parse(Int, ARGS[2]); mkpath(dir)
if get(ENV, "ONE", "") == "1"
    for i in eachindex(ROUTES); write_file(joinpath(dir, "one_$(ROUTES[i].first).jl"), [(Xoshiro(seed + i), [i])]); end
else
    skip = Set(Symbol.(split(get(ENV, "SKIP", ""), ',')))
    ok = [i for i in eachindex(ROUTES) if !(ROUTES[i].first in skip)]
    for f in 1:parse(Int, ARGS[4])
        write_file(joinpath(dir, "r$(seed)_$f.jl"), [(rng = Xoshiro(1000 * seed + 100 * f + i); (rng, rand(rng, ok, rand(rng, 2:4)))) for i in 1:parse(Int, ARGS[3])])
    end
end
