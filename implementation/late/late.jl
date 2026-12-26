# late.jl: random programs of definitions, memberships and calls in random order (finding 1018), in a session and over package images.
#   julia --project=<TraitWorld> late.jl session <first seed> <last seed>
#   julia --project=<TraitWorld> late.jl gen <directory> <seed>                    the packages A, M, N, S, T of one program
#   julia --project=<TraitWorld> late.jl image <seed> <order>                      loads them in the order given (as A,S,M,T,N) and calls after each load
# (Each caller is itself called with no inference: v1.13.2 loses what `applicable` rests on where a constant-propagated result carries it, README.)
# A program has functions, each with a few methods at random signatures, and callers of them whose arguments are known by types that name sets. An event defines a method, deletes one, or declares a
# membership. After each event every caller is called with values of concrete types that its argument types take, and its answer is compared with the program's meaning: the most specific of the
# function's methods whose signature the values' types are under, asked method by method, with no cache and no compiled code. On another answer the caller's source is compiled once more, under a new name:
# STALE: the new code answers otherwise than the kept code. LOOKUP: it answers the same, so a lookup made now errs too (finding 968: a set does not meet a tuple type that is not concrete). The types and signatures are those of ../drops/gen.jl.
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error); include("../drops/gen.jl")
const VALUES = ["D1()", "D2()", "D3()", "N1()", "1", "nothing", "[D1()]", "[D2()]", "[D3()]", "[N1()]", "[1]", "[[D1()]]", "[[D2()]]", "[[[D1()]]]", "Ph{D1}()", "Ph{D2}()", "Ph{V{D1}}()", "Qh{D1,D2}()", "Qh{D1,D1}()", "Qh{V{D1},D1}()", "Bd{D1}()", "Bd{V{D1}}()", "Bv{V{D1}}()",
    "(D1(), 1)", "([D1()], 1)", "(D1(), D2())", "(D1(), D1())", "(D2(), D2())", "(D1(),)", "(D3(),)", "([D1()],)", "()", "(1, [D1()])", "(1, D1())", "(D1(), D2(), D2())", "([D1()], [D1()])", "([D1()], D1())", "(D1(), [D1()])", "D1", "D2", "D3", "AD", "V{D1}", "V{D2}", "V", "V{V{D1}}", "Int", "Ph{D1}", "Union{D1,D2}"]
struct Fun; i::Int; n::Int; callee::String; pre::String; callers::Vector{Tuple{String,String,Vector{String}}}; end      # callers: (name, source, the arguments' types)
signature(rng, f, k) = begin
    pick(v) = rand(rng, v); chance(p) = rand(rng) < p; b = ""
    if chance(0.35); as = [chance(0.75) ? pick(SHARED) : pick(MTY) for _ in 1:f.n]; any(a -> occursin(r"\bT\b", a), as) || (as[1] = "T"); b = "T" * pick(BNDS)
    else as = [pick(MTY) for _ in 1:f.n]; end
    g = f.callee == "Fn" ? "(::Fn$(f.i){D1})" : f.callee == "W" ? "W$(f.i)" : "g$(f.i)"
    string(g, "(", join(["x$j::$a" for (j, a) in enumerate(as)], ", "), chance(0.08) ? "..." : "", ")", isempty(b) ? "" : " where {$b}", " = $k")
end
# a caller knows its arguments by a field's type, by an assertion, or by `isa`; it calls, asks `applicable`, `invoke`s or splats
function caller(rng, f, c)
    pick(v) = rand(rng, v); n = f.n; ts = [rand(rng) < 0.85 ? pick(QTY) : pick(PLAINQ) for _ in 1:n]; all(in(PLAINQ), ts) && (ts[1] = pick(["X", "V{<:X}", "Type{<:X}"]))
    g = f.callee == "Fn" ? "Fn$(f.i){D1}()" : f.callee == "W" ? "W$(f.i)" : "g$(f.i)"; name = "c$(f.i)_$c"; how = pick([:field, :assert, :assert, :isa]); what = pick([:call, :call, :call, :call, :applicable, :splat, :invoke])
    xs = how === :field ? ["h.x$j" for j in 1:n] : ["y$j" for j in 1:n]; body = what === :call ? "$g($(join(xs, ", ")))" : what === :applicable ? "applicable($g, $(join(xs, ", ")))" : what === :splat ? "$g(($(join(xs, ", ")),)...)" : "invoke($g, Tuple{$(join(ts, ", "))}, $(join(xs, ", ")))"
    src = how === :field ? "struct H$name; $(join(["x$j::$t" for (j, t) in enumerate(ts)], "; ")); end\n@noinline $name(h::H$name) = $body\n$name(xs...) = Base.inferencebarrier($name)(H$name(xs...))" :
        how === :assert ? "@noinline $name(r::Base.RefValue{Any}) = (z = r[]::Tuple; $(join(["y$j = getfield(z, $j)::$(ts[j])" for j in 1:n], "; ")); $body)\n$name(xs...) = Base.inferencebarrier($name)(Ref{Any}(xs))" :
        "@noinline $name(r::Base.RefValue{Any}) = (z = r[]::Tuple; $(join(["y$j = getfield(z, $j); y$j isa $(ts[j]) || error(\"no\")" for j in 1:n], "; ")); $body)\n$name(xs...) = Base.inferencebarrier($name)(Ref{Any}(xs))"
    (name * "|" * string(what), src, ts)
end
function program(rng; nf = 8, nc = 2)
    fs = Fun[]
    for i in 1:nf
        f0 = Fun(i, rand(rng, [1, 1, 1, 2]), rand(rng, ["g", "g", "g", "Fn", "W"]), "function g$i end; struct W$i; W$i(::Val{0}) = 0; end; struct Fn$i{T} end", []); f = Fun(f0.i, f0.n, f0.callee, f0.pre, [caller(rng, f0, c) for c in 1:nc]); push!(fs, f)
    end
    fs
end
struct Event; kind::Symbol; f::Int; src::String; end
function events(rng, fs, n; k0 = 100)
    ms = shuffle(rng, EVENTS); evs = Event[]
    for k in 1:n
        r = rand(rng); push!(evs, r < 0.55 ? (i = rand(rng, 1:length(fs)); Event(:method, i, signature(rng, fs[i], k0 + k))) : r < 0.6 ? Event(:delete, rand(rng, 1:length(fs)), string(rand(rng, 1:99))) : Event(:member, 0, "@implement " * pop!(ms)))
    end
    evs
end
fval(M, f) = (g = Base.invokelatest(getglobal, M, Symbol(f.callee == "Fn" ? "Fn" : f.callee == "W" ? "W" : "g", f.i)); f.callee == "Fn" ? Core.eval(M, Meta.parse("Fn$(f.i){D1}()")) : g)
own(m) = !(m.module in (Core, Base)) && isempty(filter(==(Val{0}), collect(Any, Base.unwrap_unionall(m.sig).parameters)))
# the meaning: the most specific method whose signature the values' types are under
const RES = IdDict{Method,Any}()     # what each method returns: its constant
function result(m::Method)
    get!(RES, m) do; for s in Base.uncompressed_ir(m).code; s isa Core.ReturnNode && return s.val isa Core.Const ? s.val.val : s.val; end; nothing; end
end
function meaning(cand::Vector{Method}, tt)
    ap = Method[m for m in cand if tt <: m.sig]; isempty(ap) && return :none
    for m in ap; all(o -> o === m || Base.morespecific(m, o), ap) && return result(m); end
    :none
end
sigt(@nospecialize x) = x isa Type ? Type{x} : typeof(x)
dump_code(c) = for m in methods(c), mi in Base.specializations(m); isdefined(mi, :cache) || continue; ci = mi.cache; while true; println("    CODE ", mi, " worlds ", (ci.min_world, ci.max_world), " flags ", ci.flags, " result ", ci.rettype, isdefined(ci, :rettype_const) ? ci.rettype_const : "", " edges ", ci.edges); isdefined(ci, :next) || break; ci = ci.next; end; end
answer(c, xs) = try Base.invokelatest(c, xs...) catch e; e isa MethodError ? :none : e isa ErrorException ? :no : e; end
const COPIES = Ref(0)
function again(st, name, src, xs)
    n = "$(name)_again$(COPIES[] += 1)"; Core.eval(st.where, Meta.parseall(replace(src, Regex("\\bH$name\\b") => "H$n", Regex("\\b$name\\b") => n))); answer(Base.invokelatest(getglobal, st.where, Symbol(n)), xs)
end
function check(M, fs, tag, st)
    vals = Any[]; for v in VALUES; try push!(vals, Core.eval(M, Meta.parse(v))); catch; end; end; mods = M isa Module ? [M] : M
    for f in fs
        F = Base.invokelatest(fval, first(mods), f); cand = Base.invokelatest() do; Method[m for m in methods(F) if own(m)]; end
        for (nw, src, ts) in f.callers
            name, what = split(nw, "|"); isdefined(st.where, Symbol(name)) || continue; c = Base.invokelatest(getglobal, st.where, Symbol(name)); T = Any[]; try for t in ts; push!(T, Core.eval(first(mods), Meta.parse(t))); end; catch; continue; end
            per = [Any[v for v in vals if Base.invokelatest(isa, v, T[j])] for j in 1:f.n]; any(isempty, per) && continue
            combos = f.n == 1 ? Any[(v,) for v in per[1]] : Any[(rand(st.rng, per[1]), rand(st.rng, per[2])) for _ in 1:24]
            for xs in combos
                tt = Tuple{sigt(F), map(sigt, xs)...}; want = Base.invokelatest(meaning, cand, tt)
                if what == "applicable"; want = want !== :none
                elseif what == "invoke" # the most specific method that covers the types asked
                    it = Base.invokelatest(() -> Base.rewrap_unionall(Tuple{sigt(F), T...}, Any)); want = Base.invokelatest(meaning, cand, it); end
                got = answer(c, xs)
                got === :no && continue; st.asked[] += 1
                got === want && continue
                fresh = again(st, name, src, xs)     # the same source, compiled now: with the same answer it is the lookup itself that errs (finding 968), not kept code
                if fresh === got; st.lookup[] += 1; get(ENV, "SHOWL", "") == "" || println("LOOKUP $(st.id) $tag: $name($(join(map(sigt, xs), ", "))) gives $(repr(got)), means $(repr(want))\n    ", replace(src, "\n" => "; ")); break; end
                st.stale[] += 1; println("STALE $(st.id) $tag: $name($(join(map(sigt, xs), ", "))) gives $(repr(got)), compiled now $(repr(fresh)), means $(repr(want))\n    ", replace(src, "\n" => "; "), "\n    methods ", join([string(m.sig, " = ", Base.invokelatest(result, m)) for m in cand], "; "), "\n    done ", join(st.hist, " | ")); haskey(ENV, "DUMP") && Base.invokelatest(dump_code, c); return false
            end
        end
    end
    true
end
function apply(M, fs, e)
    e.kind === :delete || (Core.eval(M, Meta.parseall(e.src)); return true)
    ms = Base.invokelatest(() -> Method[m for m in methods(fval(M, fs[e.f])) if own(m)]); isempty(ms) && return false; Base.delete_method(ms[mod1(parse(Int, e.src), length(ms))]); true
end
function session(seed)
    rng = Xoshiro(seed); M = Module(Symbol(:R, seed)); Core.eval(M, :(using TraitWorld; eval(x) = Core.eval(@__MODULE__, x))); Core.eval(M, Meta.parseall(TYPES)); fs = program(rng)
    st = (; id = "seed $seed", rng, asked = Ref(0), stale = Ref(0), lookup = Ref(0), hist = String[], where = M)
    for f in fs; Core.eval(M, Meta.parseall(f.pre)); for k in 1:rand(rng, 0:2); try s = signature(rng, f, 10 + k); Core.eval(M, Meta.parseall(s)); push!(st.hist, s); catch; end; end; for c in f.callers; Core.eval(M, Meta.parseall(c[2])); end; end
    for e in shuffle(rng, EVENTS)[1:3]; try Core.eval(M, Meta.parseall("@implement $e")); push!(st.hist, "+$e"); catch; end; end
    good = check(M, fs, "first", st)
    for e in events(rng, fs, 16)
        good || break; (try apply(M, fs, e) catch; false end) || continue; push!(st.hist, e.kind === :delete ? "delete a method of $(e.f)" : e.src); good = check(M, fs, "after `" * last(st.hist) * "`", st)
    end
    println("SEED session $seed asked $(st.asked[]) stale $(st.stale[]) lookup $(st.lookup[])")
end
# the packages: A the types, functions, first methods and memberships, and callers; M, N methods (N callers of its own too); S, T memberships (T a method of each kind too)
function gen(D, seed)
    rng = Xoshiro(seed); fs = program(rng; nf = 10); u5(n) = string(Base.UUID(UInt128(0x5b7f0a526a0e4c398a531f3d) << 32 + seed * 8 + findfirst(==(n), ["A", "M", "N", "S", "T"]))); nm(n) = "Lt$seed$n"
    tw = match(r"uuid\s*=\s*\"([^\"]+)\"", read(joinpath(ENV["LIB"], "Project.toml"), String))[1]; tryev(s) = "try; eval(Meta.parseall($(repr(s)))); catch; end"
    pkg(n, deps, src) = (mkpath(joinpath(D, nm(n), "src")); write(joinpath(D, nm(n), "src", nm(n) * ".jl"), "module $(nm(n))\nusing TraitWorld\n$src\nend\n");
        write(joinpath(D, nm(n), "Project.toml"), "name = \"$(nm(n))\"\nuuid = \"$(u5(n))\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$tw\"\n" * join(["$(nm(d)) = \"$(u5(d))\"\n" for d in deps])))
    names_ = "using $(nm("A")); import $(nm("A")): AD, AP, D1, D2, D3, N1, Ph, Qh, X, Y, Z, X2, P, R1, Bd, Bv, V, " * join(["g$(f.i), W$(f.i), Fn$(f.i)" for f in fs], ", ")
    # (a package may not overwrite a method: the signatures of one function are kept apart by a scratch module)
    S = Module(:Scratch); Core.eval(S, :(using TraitWorld)); Core.eval(S, Meta.parseall(TYPES)); for f in fs; Core.eval(S, Meta.parseall(f.pre)); end
    fresh(i, s) = (n0 = Base.invokelatest(() -> length(methods(fval(S, fs[i])))); try Core.eval(S, Meta.parseall(s)) catch; return false; end; Base.invokelatest(() -> length(methods(fval(S, fs[i])))) > n0)
    ms(n, k0) = (out = String[]; for k in 1:n; i = rand(rng, 1:length(fs)); s = signature(rng, fs[i], k0 + k); fresh(i, s) && push!(out, tryev(s)); end; join(out, "\n"))
    evs = shuffle(rng, EVENTS); mem(r) = join([tryev("@implement $e") for e in evs[r]], "\n")
    warm(fs2) = join(["for v in Any[$(join(VALUES[1:16], ", "))]; $(string(first(split(c[1], "|")))); try; Base.invokelatest($(first(split(c[1], "|"))), $(join(fill("v", f.n), ", "))); catch; end; end" for f in fs2 for c in f.callers], "\n")
    pre(fs2) = join(["precompile($(first(split(c[1], "|"))), ($(occursin("(h::", c[2]) ? "H" * first(split(c[1], "|")) : "Base.RefValue{Any}"),))" for f in fs2 for c in f.callers], "\n")
    pkg("A", String[], TYPES * mem(1:3) * "\n" * join([f.pre for f in fs], "\n") * "\n" * ms(12, 10) * "\n" * join([c[2] for f in fs for c in f.callers], "\n") * "\n" * pre(fs))
    own2 = [Fun(f.i, f.n, f.callee, "", [caller(rng, f, "n1")]) for f in fs]
    pkg("M", ["A"], names_ * "\n" * ms(14, 100)); half = join([c[2] for f in own2 for c in f.callers], "\n") * "\n" * pre(own2)
    pkg("N", ["A"], names_ * "\n" * half * "\n" * ms(14, 200)); pkg("S", ["A"], names_ * "\n" * mem(4:12)); pkg("T", ["A"], names_ * "\n" * ms(6, 300) * "\n" * mem(13:20))
    open(io -> Base.invokelatest(show, io, [(f.i, f.n, f.callee, "", [c for c in f.callers]) for f in [fs; own2]]), joinpath(D, "prog-$seed"), "w")
end
function image(seed, order)
    fs = [Fun(x...) for x in Core.eval(Main, Meta.parse(read(joinpath(ENV["PKD"], "prog-$seed"), String)))]; asked = Ref(0); stale = Ref(0); lookup = Ref(0); hist = String[]
    for n in split(order, ",")
        Core.eval(Main, Meta.parse("using Lt$seed$n")); push!(hist, n); A = Base.invokelatest(getglobal, Main, Symbol("Lt$(seed)A"))
        for w in ("A", "N"); w in hist || continue; W = Base.invokelatest(getglobal, Main, Symbol("Lt$seed$w")); st = (; id = "seed $seed", rng = Xoshiro(seed), asked, stale, lookup, hist = [order], where = W)
            check(A, w == "A" ? fs[1:end÷2] : fs[end÷2+1:end], "code of $w after $n", st) || (println("SEED image $seed asked $(asked[]) stale $(stale[]) lookup $(lookup[])"); return); end
    end
    println("SEED image $seed asked $(asked[]) stale $(stale[]) lookup $(lookup[])")
end
ARGS[1] == "session" ? foreach(session, parse(Int, ARGS[2]):parse(Int, ARGS[3])) : ARGS[1] == "gen" ? gen(ARGS[2], parse(Int, ARGS[3])) : image(parse(Int, ARGS[2]), ARGS[3])
