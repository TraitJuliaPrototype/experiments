# rounds.jl <first seed> <count>, on the base, whose check seeks callers between its rounds as a build does: generated programs whose sets grow over the
# rounds, and which code that holds after the last round rests on code that ended. PATCH=1: with the notes carried by the answers. SHOW=1: the program
using TraitWorld, Random
const TW = TraitWorld; const CC = Core.Compiler
get(ENV, "PATCH", "") == "1" && include(joinpath(@__DIR__, "fix951base.jl"))
const HEAD = quote
    using TraitWorld
    @trait Animal begin
        legs(::Self)::Int
    end
    struct Dog; n::Int; end
    legs(d::Dog)::Int = d.n
    @implement Animal Dog
    struct Pet{T}; x::T; end
    legs(p::Pet{T}) where {T} = (T === Int ? p.x + 40 : 7)::Int
    @implement Animal Pet{T} where {T}
    loud(d::Dog) = d.n; loud(d::Pet{Int}) = d.x + 41; loud(d::Pet) = 9
    struct Held; a::Animal; end
    mutable struct Box; a::Animal; end
    struct Two{A}; a::A; n::Int; end
    const LOG = Int[]
    lone(d::Dog, k) = d.n; lone(d::Pet{Int}, k) = Int(k); lone(d, k) = 3
end
pick(r, xs) = xs[rand(r, 1:length(xs))]
animal(r) = pick(r, [:(h.a), :(b.a), :(v[k]), :(Pet(n)), :(Dog(n)), :(h.a), :(b.a), :(Pet(Pet(n)))])
holder(r) = pick(r, [:h, :h, :(Held($(animal(r)))), :(Held(Pet(n))), :(Held(Pet("a"))), :(Held(Dog(n)))])
boxed(r) = pick(r, [:b, :b, :(Box($(animal(r)))), :(Box(Pet(1.5)))])
int(r) = pick(r, [:n, :k, 1, 2, 3, :(n + 1)])
function leaf(r)
    c = rand(r, 1:6)
    c == 1 && return :(loud($(animal(r))))
    c == 2 && return :(legs($(animal(r))))
    c == 3 && return :(push!(v, $(animal(r))); 0)
    c == 4 && return :(b.a = $(animal(r)); 1)
    c == 5 && return :(lone($(animal(r)), $(int(r))))
    return int(r)
end
function body(r, i, d)
    c = rand(r, 1:8)
    (d <= 0 || i == 1 && c < 5) && return leaf(r)
    c <= 4 && return :($(Symbol(:f, rand(r, 1:i-1)))($(holder(r)), $(boxed(r)), v, $(int(r)), $(int(r))))
    c == 5 && return :(k == $(rand(r, 1:3)) ? $(body(r, i, d - 1)) : $(body(r, i, d - 1)))
    c == 6 && return :(k == $(rand(r, 1:3)) ? length(string(k)) : $(body(r, i, d - 1)))
    return :($(body(r, i, d - 1)) + $(body(r, i, d - 1)))
end
function program(seed)
    r = Xoshiro(seed); nf = rand(r, 3:8); q = Any[HEAD.args...]
    for i in 1:nf
        f = :($(Symbol(:f, i))(h::Held, b::Box, v::Vector{Animal}, n::Int, k::Int) = $(body(r, i, 3)))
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
function each_code(f, m::Module)
    for s in names(m; all = true)
        isdefined(m, s) || continue
        g = getglobal(m, s); g isa Union{Function,Type} || continue
        for me in methods(g), mi in Base.specializations(me)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing; f(ci); ci = isdefined(ci, :next) ? ci.next : nothing; end
        end
    end
end
function rests(m)
    live = Core.CodeInstance[]; found = String[]
    each_code(ci -> ci.owner isa CC.ClosedCheck && ci.max_world == typemax(UInt) && push!(live, ci), m)
    cached(ci) = ccall(:jl_mi_cache_has_ci, Cint, (Any, Any), CC.get_ci_mi(ci), ci) != 0
    for ci in live
        seen = Base.IdSet{Any}(); work = Any[ci]
        while !isempty(work)
            c = pop!(work); c in seen && continue; push!(seen, c)
            named = Any[e for e in c.edges if e isa Core.CodeInstance && e.owner === ci.owner]
            src = c.inferred; src isa Core.CodeInfo && for st in src.code
                Meta.isexpr(st, :(=)) && (st = st.args[2]); Meta.isexpr(st, :invoke) && st.args[1] isa Core.CodeInstance && push!(named, st.args[1])
            end
            for e in named
                if e.max_world != typemax(UInt); push!(found, string(CC.get_ci_mi(ci), " on ", CC.get_ci_mi(e)))
                elseif !cached(e); push!(work, e); end
            end
        end
    end
    return unique(found)
end
# the code the entry reaches by the calls of the trees, as a build's compile queue does, that has ended
function reached(m)
    out = String[]; seen = Base.IdSet{Any}(); work = Any[]
    each_code(ci -> ci.owner isa CC.ClosedCheck && ci.max_world == typemax(UInt) && CC.get_ci_mi(ci).def.name === :main && push!(work, (ci, "main")), m)
    while !isempty(work)
        (c, way) = pop!(work); c in seen && continue; push!(seen, c)
        c.max_world == typemax(UInt) || push!(out, way)
        src = c.inferred; src isa Core.CodeInfo && for st in src.code
            Meta.isexpr(st, :(=)) && (st = st.args[2]); Meta.isexpr(st, :invoke) && st.args[1] isa Core.CodeInstance && push!(work, (st.args[1], string(way, " > ", CC.get_ci_mi(st.args[1]).def.name)))
        end
    end
    return out
end
if abspath(PROGRAM_FILE) == @__FILE__
    n = [0, 0, 0, 0]
    for seed in parse(Int, ARGS[1]) .+ (0:parse(Int, ARGS[2])-1)
        q = program(seed); m = Module(Symbol(:G, seed))
        if get(ENV, "SHOW", "") == "1"; println("# seed $seed"); foreach(x -> println(Base.remove_linenums!(x)), q[2:end]); end
        for e in q; Core.eval(m, e); end
        Base.invokelatest() do
            TW._drop_kept_checks!(); ok = isfullytyped(fully_typed(getglobal(m, :main), (Vector{String},))); found = rests(m); way = reached(m); n[4] += !isempty(way); n[1] += 1; n[2] += ok; n[3] += !isempty(found)
            get(ENV, "TREES", "") == "1" && each_code(m) do ci
                ci.owner isa CC.ClosedCheck && CC.get_ci_mi(ci).def.name in (:main, :f1, :f2, :f3) || return
                println(ci.def, " ", ci.max_world == typemax(UInt) ? "holds" : "ENDED", " id ", objectid(ci) % 10000, " edges ", [string(e.def.def.name, "#", objectid(e) % 10000, ccall(:jl_mi_cache_has_ci, Cint, (Any, Any), CC.get_ci_mi(e), e) == 0 ? " uncached" : "") for e in ci.edges if e isa Core.CodeInstance])
                ci.inferred isa Core.CodeInfo && for (i, st) in enumerate(ci.inferred.code); println("      %$i ", Meta.isexpr(st, :invoke) ? string("invoke #", objectid(st.args[1]) % 10000, " ", st.args[2:end]) : st); end
            end
            isempty(found) || println("RESTS seed $seed ", ok ? "accepted" : "refused", ": ", length(found), " ", first(found)); isempty(way) || println("REACHED seed $seed ", ok ? "accepted" : "refused", ": ", length(way), " ", first(way))
        end
        flush(stdout)
    end
    println("SUM programs $(n[1]) accepted $(n[2]) rests $(n[3]) reached $(n[4])"); flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
end
