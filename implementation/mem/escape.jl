# escape.jl: the ways by which an object made at a type that is not concrete leaves the frame that makes it (README §13), for widen.jl (WIDE=2) and, run by
# itself, one program for each way and each reading:   julia escape.jl <directory>   (each a module, for trim.jl with BLOCKS=1)
# `hide(x)`: the value at the set, so that `(hide(x), n)` is made at `Tuple{Animal,Int}`, which is not concrete
# (as inference knows it, and by a place that forgets it)
const HIDES = Any[:(@noinline hide(@nospecialize(x))::Animal = x), :(@noinline hide(@nospecialize(x))::Animal = (HIDDEN[] = x; HIDDEN[]::Animal))]
const ESCAPE = quote
    const HIDDEN = Base.RefValue{Any}(nothing)
    second_(o, n) = n
    struct Err <: Exception; x::Any; end
    mutable struct Slot; x::Any; end
    mutable struct Slot2; x::Any; y::Int; end
    mutable struct Big{T}; x::T; end
    struct Cl{T}; x::T; end
    const OUT = Base.RefValue{Any}(nothing)
    global gone::Any = nothing
    const MANY = Any[]
    const TABLE = IdDict{Any,Any}()
    const DICT = Dict{Int,Any}()
    @noinline put!!(s::Slot, @nospecialize(t)) = (s.x = t; s)
    @noinline puts(@nospecialize(s), @nospecialize(t)) = (setfield!(s::Union{Slot,Slot2}, :x, t); s)
    @noinline same(@nospecialize(t)) = t
    @noinline words(; kw...) = values(kw)
    @noinline named(; a, b) = (a, b)
    @noinline tail_(xs...) = xs
    @noinline tailn(n::Int, @nospecialize(xs...)) = xs
    @noinline raise(@nospecialize(t)) = throw(Err(t))
    @noinline part(@nospecialize(t)) = (t::Tuple)[1]::Animal
    # the readings, each of an object whose type the code does not know
    @noinline rd1(@nospecialize(t)) = loud((t::Tuple)[1]::Animal)
    @noinline rd2(@nospecialize(t)) = loud((t::Tuple{Animal,Int})[1])
    @noinline rd3(@nospecialize(t), k::Int) = (x = getfield(t::Tuple, k > 9 ? 2 : 1); x isa Animal ? loud(x) : 0)
    @noinline rd4(@nospecialize(t)) = t isa Tuple{Animal,Vararg{Any}} ? legs(first(t)) : 0
    @noinline rd5(@nospecialize(t)) = ((a, b) = t::Tuple{Any,Any}; loud(a::Animal))
    @noinline rd6(@nospecialize(t)) = (u = Base.tail((0, (t::Tuple{Animal,Int})...)); loud(u[1]::Animal))
    @noinline rd7(@nospecialize(t)) = (u = Core.svec((t::Tuple{Animal,Int})...); loud(u[1]::Animal))
end
# the ways: an expression that makes `(hide(x), n)`, lets it leave, and gives what comes back
const WAYS = Any[
    :global => x -> :(begin; global gone; gone = (hide($x), n); same(gone); end),
    :ref => x -> :(begin; OUT[] = (hide($x), n); OUT[]; end),
    :field => x -> :(put!!(Slot(nothing), (hide($x), n)).x),
    :other => x -> :(getfield(puts(Slot2(nothing, n), (hide($x), n)), :x)),
    :either => x -> :(begin; s = n > 5 ? Slot(1) : Slot2(1, 2); s.x = (hide($x), n); s.x; end),
    :vector => x -> :(begin; push!(MANY, (hide($x), n)); MANY[length(MANY)]; end),
    :iddict => x -> :(begin; TABLE[:a] = (hide($x), n); TABLE[:a]; end),
    :dict => x -> :(begin; DICT[k] = (hide($x), n); DICT[k]; end),
    :box => x -> :(begin; t = nothing; g_ = () -> (t = (hide($x), n); 1); g_(); t; end),
    :closure => x -> :(begin; t = (hide($x), n); OUT[] = () -> t; h_ = OUT[]; getfield(h_, 1); end),
    :task => x -> :(begin; t = Task(() -> (hide($x), n)); schedule(t); fetch(t); end),
    :channel => x -> :(begin; c = Channel{Any}(1); put!(c, (hide($x), n)); take!(c); end),
    :finalizer => x -> :(begin; o = Slot((hide($x), n)); finalizer(q -> (OUT[] = q.x; nothing), o); finalize(o); OUT[]; end),
    :address => x -> :(begin; o = Big{Any}((hide($x), n)); OUT[] = o; (unsafe_pointer_to_objref(pointer_from_objref(o))::Big{Any}).x; end),
    :raised => x -> :(try; raise((hide($x), n)); catch e; (e::Err).x; end),
    :thrown => x -> :(try; throw((hide($x), n)); catch e; e; end),
    :keywords => x -> :(Tuple(words(; a = hide($x), b = n))),
    :keyword => x -> :(named(; a = hide($x), b = n)),
    :pairs => x -> :(begin; w = words(; a = hide($x), b = n); (w.a, w.b); end),
    :convert => x -> :(convert(Tuple{Any,Int}, (hide($x), n))),
    :splat => x -> :((((hide($x), n))..., )),
    :splat3 => x -> :((n, ((hide($x), n))...)[2:3]),
    :tail => x -> :(Base.tail((n, hide($x), n))),
    :tails => x -> :(tail_(hide($x), n)),
    :tailn => x -> :(tailn(n, hide($x), n)),
    :front => x -> :(Base.front((hide($x), n, n))),
    :setindex => x -> :(Base.setindex((Dog(1), n), hide($x), 1)),
    :reverse => x -> :(reverse((n, hide($x)))),
    :map => x -> :(map(identity, (hide($x), n))),
    :ntuple => x -> :(begin; y = hide($x); ntuple(i -> i == 1 ? y : n, 2); end),
    :merge => x -> :(Tuple(merge((; a = Dog(1)), (; a = hide($x), b = n)))),
    :pair => x -> :(begin; OUT[] = Pair{Any,Any}(1, (hide($x), n)); (OUT[]::Pair{Any,Any}).second; end),
    :nested => x -> :(begin; OUT[] = ((hide($x), n), n); (OUT[]::Tuple)[1]; end),
    :twice => x -> :(begin; OUT[] = (hide(Dog(n)), n); OUT[] = (hide($x), n); same(OUT[]); end),
    :phi => x -> :(n > 5 ? (hide(Dog(1)), n) : (hide($x), n)),
    :compiled => x -> :(Base.compilerbarrier(:type, (hide($x), n))),
    :invokelatest => x -> :(Base.invokelatest(same, (hide($x), n)))]
const READS = Any[t -> :(rd1($t)), t -> :(rd2($t)), t -> :(rd3($t, k)), t -> :(rd4($t)), t -> :(rd5($t)), t -> :(rd6($t)), t -> :(rd7($t))]
# the program of a way and a reading, as a module
function escape_module(io, name, make, read)
    println(io, "module $name")
    for x in Any[HEAD.args..., HIDES[parse(Int, get(ENV, "HIDE", "1"))], ESCAPE.args...]; println(io, replace(string(Base.remove_linenums!(deepcopy(x))), r"#=.*?=#" => "")); end
    println(io, "run_(n::Int, k::Int)::Int = ", replace(string(Base.remove_linenums!(read(make(:(Pet(n)))))), r"#=.*?=#" => ""))
    println(io, "run(args::Vector{String}) = println(Core.stdout, run_(length(args), 3))\nend")
end
if abspath(PROGRAM_FILE) == @__FILE__
    include(joinpath(get(ENV, "KEPT", joinpath(@__DIR__, "..", "kept-review")), "rounds.jl"))
    all_ = [(way, j, make, read) for (way, make) in WAYS for (j, read) in enumerate(READS)]
    # (a file for each way; FILES=n: n files, for the gate, with the names of the programs)
    files = haskey(ENV, "FILES") ? (n = parse(Int, ENV["FILES"]); ["e$i" => all_[i:n:end] for i in 1:n]) : ["e$way" => filter(x -> x[1] === way, all_) for (way, _) in WAYS]
    for (file, programs) in files
        open(joinpath(ARGS[1], file * ".jl"), "w") do io
            for (i, (_, _, make, read)) in enumerate(programs); escape_module(io, "G$i", make, read); end
            println(io, "function (@main)(args::Vector{String})")
            for i in eachindex(programs); println(io, "    println(Core.stdout, \"G$i\"); try; G$i.run(args); catch; println(Core.stdout, \"RAISED\"); end"); end
            println(io, "    return 0\nend")
        end
        haskey(ENV, "FILES") && write(joinpath(ARGS[1], file * ".names"), join(["$way/$j" for (way, j, _, _) in programs], ' '))
    end
end
