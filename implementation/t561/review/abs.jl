# (a, b, c) Code compiled before random memberships (declared and taken back), then: old code against fresh code and against the value itself, and an invariant over every
# valid instance that rests on an absence: no value is both of the member type and of the set, and the loader's lookup of the edge meets nothing.
include("types.jl")
const CC = Base.Compiler
const FORMS = ["(r -> r.x isa SET)", "(r -> (y = r.x; y isa SET ? 1 : 0))", "(r -> g(r.x))", "(r -> (t = (r.x, 1); t isa Tuple{SET,Int}))", "(r -> va(r.x, 2))", "(r -> (z = 0; for y in Any[r.x]; y isa SET && (z += 1); end; z))",
    "(r -> r.x isa Union{SET,Nothing})", "(r -> (s = r.s; s isa DECL))", "(r -> (s = r.s; t = (s, 1); t[1] isa DECL ? 1 : 0))", "(r -> typeof(r.x) <: SET)", "(r -> try; (r.x::SET); 1; catch e; nameof(typeof(e)); end)", "(r -> (s = r.s; h(s)))", "(r -> (s = r.s; k(s, s)))"]
issig(s) = (u = Base.unwrap_unionall(s); u isa DataType && u.name === Tuple.name && length(u.parameters) == 3 && u.parameters[1] === typeof(Core.implements))
edges() = (d = Core.methodtable.backedges; b = get(IdDict{Any,Any}(d[i] => d[i+1] for i in 1:2:length(d) if isassigned(d, i) && isassigned(d, i + 1)), typeof(Core.implements).name, Any[]); Any[(b[i], b[i+1]) for i in 1:2:length(b)])
met(sig) = isdefined(CC, :absence_lookup) ? !isempty(CC.absence_lookup(sig, Base.get_world_counter())[1]) : false
parts(sig) = (vars = Dict{Any,Any}(); u = Base.unwrap_unionall(sig); f(p) = (q = p.parameters[1]; q isa TypeVar ? q.ub : q); (f(u.parameters[2]), f(u.parameters[3]), u.parameters[3].parameters[1] isa TypeVar))
function run(seed)
    rng = Xoshiro(seed); M = newmod(); vals = Any[Base.invokelatest(ev, M, v) for v in VALS]; bad = String[]; d = Any[]; asked = 0
    set = rand(rng, ["Q", "Q", "R", "P{Int}", "P", "S1", "All{Ad,Q}", "All{Ab,Q}", "All{Q,R}"]); s0 = replace(set, r"All\{\w+,(\w+)\}" => s"\1")
    for x in ("@noinline g(@nospecialize(x::$set)) = 1", "g(@nospecialize(x)) = 0", "@noinline va(xs...) = (xs isa Tuple{$set,Any}, xs[1] isa $set, length(xs))", "mutable struct H{T}; x::T; s::$s0; H{T}(x) where {T} = (r = new{T}(x); r); H{T}(x, s) where {T} = new{T}(x, s); end")
        ev(M, x)
    end
    for _ in 1:rand(rng, 0:3); s, m = member(rng); declare(M, s, m) && push!(d, (s, m)); end
    cs = Any[]
    Base.invokelatest() do
        for _ in 1:12
            t = rtype(rng, 1); T = try ev(M, t) catch; continue end
            T isa Type && T !== Union{} || continue
            js = [i for i in eachindex(vals) if vals[i] isa T]; isempty(js) && continue
            ev(M, "h(@nospecialize(x::$t)) = 1"); isdefined(M, :hh) || ev(M, "h(@nospecialize(x)) = 0"); ev(M, "k(@nospecialize(x::$t), @nospecialize(y::$t)) = 2"); isdefined(M, :hh) || ev(M, "k(@nospecialize(x), @nospecialize(y)) = 0"); ev(M, "hh = 1")
            f = rand(rng, FORMS); src = replace(f, "SET" => set, "DECL" => t); push!(cs, (src, t, T, js, ev(M, src)))
        end
    end
    HT = Base.invokelatest(getglobal, M, :H); S0 = Base.invokelatest(ev, M, s0)
    ask(f, T, x, s) = try (s === nothing ? f(HT{T}(x)) : f(HT{T}(x, something(s)))) catch e; nameof(typeof(e)) end
    holds() = Any[Some(v) for v in vals if v isa S0]
    Base.invokelatest() do
        for (src, t, T, js, f) in cs; precompile(f, (HT{T},)); hs = holds(); ask(f, T, vals[js[1]], isempty(hs) ? nothing : hs[1]); end
    end
    for step in 1:4
        for _ in 1:rand(rng, 1:2); s, m = member(rng); declare(M, s, m) && push!(d, (s, m)); end
        if rand(rng) < 0.35 && !isempty(d)
            i = rand(rng, eachindex(d)); s, m = d[i]; (try ev(M, "delete_membership($s, $m)"); true catch; false end) && deleteat!(d, i)
        end
        Base.invokelatest() do
            hs = holds(); setT = ev(M, set)
            for (sig, ci) in edges()
                (issig(sig) && ci.max_world == typemax(UInt)) || continue
                X, S, wide = parts(sig); (X isa Type && S isa Type && parentmodule(Base.unwrap_unionall(X)) === M) || continue
                met(sig) && push!(bad, "LOOKUP step $step: a valid instance rests on ($S, $X), whose lookup meets a membership; $d")
                for (v, x) in zip(VALS, vals); (x isa S && x isa X && (wide || typeof(x) === S)) && push!(bad, "INV step $step: a valid instance rests on ($S, $X), and $v is in both; $d"); end
            end
            for (src, t, T, js, f) in cs, j in js, s in (occursin("r.s", src) ? hs : Any[nothing])
                (s !== nothing && j != js[1]) && continue
                o = ask(f, T, vals[j], s); w = Base.invokelatest(ask, ev(M, src), T, vals[j], s); asked += 1
                isequal(o, w) || push!(bad, "OLD step $step: $src at $t, $(s === nothing ? VALS[j] : repr(something(s))): $o, fresh $w; $d")
                startswith(src, "(r -> r.x isa $set)") && !isequal(w, vals[j] isa setT) && push!(bad, "FRESH step $step: $src at $t, $(VALS[j]): $w; $d")
            end
        end
    end
    return asked, length(edges()), bad
end
let lo = parse(Int, ARGS[1]), hi = parse(Int, ARGS[2]), n = 0, ne = 0, w = 0
    for s in lo:hi
        print(stderr, s, " "); a, e, bad = Base.invokelatest(run, s); n += a; ne += e; w += !isempty(bad)
        for k in ("LOOKUP", "INV", "OLD", "FRESH"); b = filter(startswith(k), bad); isempty(b) || println("seed $s WRONG ", length(b), ": ", first(replace(first(b), r"var\"##F#\d+\"\." => "", "Main." => ""), 480)); end; flush(stdout)
    end
    println("seeds ", hi - lo + 1, ", asked ", n, ", edges ", ne, ", wrong seeds ", w)
end
