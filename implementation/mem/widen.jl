# widen.jl <directory> <first seed> <programs a file> <files>: the generator of ../kept-review/rounds.jl widened by the places that it does not make (README §3, §12):
# globals, tuples in containers, structs known by their family, dictionaries, tasks, atomic stores, constants made while the program loads, at any depth. Each program
# has 8 member types of its own, so that a type is forgotten at few places. As ../kept-review/many.jl, many programs in one file, for trim.jl. SHOW=1: prints them
include(joinpath(get(ENV, "KEPT", joinpath(@__DIR__, "..", "kept-review")), "rounds.jl"))
const WIDE = [quote
        struct Tag{N}; n::Int; end
        tag(t::Tag{N}) where {N} = 100N + t.n
        loud(d::Pet{Tag{N}}) where {N} = 1000 + tag(d.x)
        struct Cell{T}; v::T; end
        mutable struct At; @atomic a::Animal; end
        mutable struct Loose; @atomic a::Any; end
        global zoo::Animal = Dog(1)
        global bag::Any = Dog(1)
        const TS = Tuple{Animal,Int}[(Dog(1), 1)]
        const CS = Cell[Cell(1), Cell("a"), Cell(1.5), Cell(Dog(1))]
        const DS = Dict{Int,Animal}(1 => Dog(1))
        const IDS = IdDict{Int,Animal}(1 => Dog(1))
        const AT = At(Dog(1)); const LO = Loose(Dog(1))
        const ATM = AtomicMemory{Animal}(undef, 1); @atomic ATM[1] = Dog(1)
        second(old, new) = new
        nest(x, d) = d == 0 ? x : nest(d % 2 == 0 ? Any[x] : Ref{Any}(x), d - 1)
        inner(@nospecialize(x))::Animal = x isa Vector{Any} ? inner(x[1]) : x isa Base.RefValue{Any} ? inner(x[]) : x isa Animal ? x : Dog(5)
    end]
tagged(r) = :(Pet(Tag{$(rand(r, 1:8))}(n)))
beast(r) = rand(r) < 0.7 ? tagged(r) : animal(r)
const LEAVES = Any[
    r -> :(begin; global zoo; zoo = $(beast(r)); 1; end), r -> :(loud(zoo)),
    r -> :(begin; global bag; bag = $(beast(r)); 1; end), r -> :(loud(bag::Animal)),
    r -> :(push!(TS, ($(beast(r)), n)); 1), r -> :(loud(TS[length(TS)][1])), r -> :(lone(TS[length(TS)]...)),
    r -> :(push!(CS, Cell($(tagged(r)))); 1), r -> :(loud(CS[length(CS)].v::Animal)),
    r -> :(DS[k] = $(beast(r)); 1), r -> :(loud(get(DS, k, DS[1]))),
    r -> :(IDS[k] = $(beast(r)); 1), r -> :(sum(p -> legs(p.second), IDS)),
    r -> :(begin; t = Task(() -> $(beast(r))); schedule(t); loud(fetch(t)::Animal); end),
    r -> :(@atomic(AT.a = $(beast(r))); 1), r -> :(@atomicswap(AT.a = $(beast(r))); 1), r -> :(modifyproperty!(AT, :a, second, $(beast(r)), :sequentially_consistent); 1),
    r -> :(@atomicreplace(AT.a, @atomic(AT.a) => $(beast(r))); 1), r -> :(loud(@atomic AT.a)), r -> :(loud((@atomicswap LO.a = $(tagged(r)))::Animal)),
    r -> :(@atomic(ATM[1] = $(beast(r))); 1), r -> :(@atomicswap(ATM[1] = $(beast(r))); 1), r -> :(loud(@atomic ATM[1])),
    r -> :(loud(inner($(Symbol(:DEEP, rand(r, 1:3)))))),
    r -> :(try; throw($(tagged(r))); catch e; loud(e::Animal); end)]
const PLAIN = leaf
# WIDE=2: the ways by which an object made at a type that is not concrete leaves its frame (escape.jl), each with a reading, between the others; a value goes through
# up to three ways, each made in a function of its own or in this one
if get(ENV, "WIDE", "1") == "2"
    include(joinpath(@__DIR__, "escape.jl"))
    push!(WIDE, ESCAPE)
    const REFUSED = (:keywords, :pairs, :merge)          # (refused where the value is known only by the set, on the base too)
    filter!(w -> !(w[1] in REFUSED), WAYS)
    # each way's local variables have names of their own: one assigned twice in a function and captured is a `Box`, which types no task it holds
    const COUNT = Ref(0)
    renamed(x, names, i) = x isa Symbol ? (x in names ? Symbol(x, i) : x) : x isa Expr ? Expr(x.head, Any[renamed(a, names, i) for a in x.args]...) : x
    way(r, x) = (COUNT[] += 1; renamed(pick(r, WAYS)[2](x), (:t, :g_, :h_, :s, :o, :c, :w, :y), COUNT[]))
    chained(r) = (x = beast(r); for _ in 1:rand(r, 0:2); x = :(part($(way(r, x)))); end; way(r, x))
    empty!(LEAVES)
    append!(LEAVES, [r -> pick(r, READS)(chained(r)), r -> pick(r, READS)(chained(r)), r -> :(begin; OUT[] = $(chained(r)); 1; end), r -> :(begin; o_ = OUT[]; o_ isa Tuple{Animal,Int} ? $(pick(r, READS)(:o_)) : 0; end),
                     r -> :(begin; push!(MANY, $(chained(r))); 1; end), r -> :(sum(x -> x isa Tuple{Animal,Int} ? legs(x[1]) : 0, MANY; init = 0)), r -> :(begin; global zoo; zoo = $(beast(r)); 1; end), r -> :(loud(zoo))])
end
wideleaf(r) = rand(r) < 0.75 ? pick(r, LEAVES)(r) : PLAIN(r)
function widebody(r, i, d)
    c = rand(r, 1:8)
    (d <= 0 || i == 1 && c < 5) && return wideleaf(r)
    c <= 4 && return :($(Symbol(:f, rand(r, 1:i-1)))($(holder(r)), $(boxed(r)), v, $(int(r)), $(int(r))))
    c == 5 && return :(k == $(rand(r, 1:3)) ? $(widebody(r, i, d - 1)) : $(widebody(r, i, d - 1)))
    return :($(widebody(r, i, d - 1)) + $(widebody(r, i, d - 1)))
end
function wideprogram(seed)
    r = Xoshiro(seed); nf = rand(r, 3:8); q = Any[HEAD.args...; (w.args for w in WIDE)...]
    length(WIDE) > 1 && push!(q, pick(r, HIDES))
    for i in 1:3
        push!(q, :(const $(Symbol(:DEEP, i)) = nest(Pet(Tag{$(rand(r, 1:12))}($i)), $(rand(r, 1:9)))))
    end
    push!(q, :(global zoo = $(pick(r, [:(Dog(2)), :(Pet(Tag{9}(2))), :(Pet(Tag{10}(2)))]))))
    for i in 1:nf
        f = :($(Symbol(:f, i))(h::Held, b::Box, v::Vector{Animal}, n::Int, k::Int)::Int = $(widebody(r, i, 3)))
        w = rand(r); rand(r) < 0.6 && (f = :(Base.@constprop :aggressive $f)); f = w < 0.4 ? :(@noinline $f) : w < 0.8 ? :(@inline $f) : f
        push!(q, f)
    end
    calls = [:($(Symbol(:f, rand(r, max(1, nf - 2):nf)))(Held($(pick(r, [:(Dog(n)), :(Pet(n)), :(v[1])]))), Box(Dog(1)), v, n, $(rand(r, 1:3)))) for _ in 1:rand(r, 1:3)]
    push!(q, :(function (@main)(args::Vector{String})
        n = length(args); v = Animal[Dog(1), Dog(2), Dog(3), Dog(4)]
        $((:(println(Core.stdout, $c)) for c in calls)...)
        return 0
    end))
    return q
end
dir, first_, n, files = ARGS[1], parse.(Int, ARGS[2:4])...
for k in 0:files-1
    open(joinpath(dir, "w$(first_ + k * n).jl"), "w") do io
        seeds = first_ + k * n .+ (0:n-1)
        for s in seeds
            println(io, "module G$s")
            for x in wideprogram(s); println(io, replace(string(Base.remove_linenums!(x)), "@main()" => "run", r"#=.*?=#" => "")); end
            println(io, "end")
        end
        println(io, "function (@main)(args::Vector{String})")
        for s in seeds; println(io, "    println(Core.stdout, \"G$s\"); try; G$s.run(args); catch; println(Core.stdout, \"RAISED\"); end"); end
        println(io, "    return 0\nend")
    end
end
