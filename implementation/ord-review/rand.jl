# rand.jl <first seed> <last seed> <arm>: random recursive programs over both policies and boundaries.
# arm: mixed (functions by facts, plain and boundaries) or twin (the same programs, every function plain; also runs on v1.13.2).
# Per program: copies of it in fresh modules, each inferred in another order. Checked:
#  T  the cached type of each instance and policy, in every order, against the order in which that function is asked first ("alone");
#  V  each entry's value against the plain twin's;
#  I  after a change (a method replaced; a more specific method for a plain higher-order function), the values against a
#     twin that had the change from the start (a stale caller), and how many instances ended.
using Random
const ARM = ARGS[3]; const MIXED = ARM == "mixed"
const N = 7
struct Prog; pol::Vector{Symbol}; ann::Vector{Symbol}; body::Vector{String}; alt::Vector{String}; ch::Int; hi::Int; end
function gen(seed)
    r = Xoshiro(seed); pick(xs) = rand(r, xs)
    arg() = pick(["x", "x", "x", "1", "2.0", "wt(x)", "wt(x) + 1", "(x,)", "(1, x)"])
    fuel() = pick(["n - 1", "n - 1", "n - 1", "n - 2", "min(n - 1, 1)"])
    function call()
        j = rand(r, 1:N); a = arg(); f = fuel()
        k = rand(r, 1:12)
        k <= 3 ? "g$j($a, $f)" : k <= 6 ? "hc(g$j, $a, $f)" : k == 7 ? "hb(g$j, $a, $f)" : k == 8 ? "sum(y -> wt(g$j(y, $f)), (x, $a))" :
        k == 9 ? "sum(y -> wt(g$j(y, $f)), [wt(x), 2])" : k == 10 ? "map(y -> g$j(y, $f), ($a, 1))" : k == 11 ? "hi(g$j, $a, $f)" : rand(r) < 0.5 ? "g$j($a, 1)" : "(h(BOX[]) + h(wt(x)) + wt(g$j($a, $f)))"
    end
    base() = pick(["x", "1", "1.5", "wt(x)", "nothing", "(1, 2.0)", "true"])
    function body()
        b = base(); c = call(); d = call(); k = rand(r, 1:9)
        e = k <= 2 ? c : k == 3 ? "wt($c) + 1" : k == 4 ? "(n > 2 ? $c : $d)" : k == 5 ? "wt($c) + wt($d)" : k == 6 ? "(wt($c), 1)" :
            k == 7 ? "(a = $c; a isa Int ? a + 1 : $d)" : k == 8 ? "(BOX[] === n ? $c : $d)" : "(wt($c) > 3 ? 1 : 2.0)"
        "n <= 0 ? $b : $e"
    end
    pol = [pick([:F, :F, :P, :B]) for _ in 1:N]; ann = [pick([:none, :none, :inline, :noinline, :fold]) for _ in 1:N]
    Prog(pol, ann, [body() for _ in 1:N], [body() for _ in 1:N], rand(r, 1:N), rand(r, 1:N))
end
const K = Ref(0)
const COMMON = """
wt(x::Int) = x; wt(x::Float64) = 1; wt(x::Bool) = 1; wt(::Nothing) = 0; wt(x::Tuple) = 1 + wt(x[1])
const BOX = Ref{Any}(2)
h(x) = 1
"""
function mk(p::Prog, twin::Bool; body = p.body, hi = 0)
    M = Module(Symbol(:M, K[] += 1)); ev(m, s) = Core.eval(m, Meta.parse("begin $s end").args |> as -> Expr(:toplevel, as...))
    ev(M, COMMON); for j in 1:N; ev(M, "function g$j end"); end
    ev(M, "@noinline hc(f, x, n) = f(x, n); hi(f, x, n) = f(x, n); function hb end")
    ev(M, "module F end; module P end"); F = Core.eval(M, :F); P = Core.eval(M, :P)
    twin || Core.eval(F, :(Base.Experimental.@compiler_options facts = true))
    names = "import ..wt, ..h, ..BOX, ..hc, ..hi, ..hb, " * join(["..g$j" for j in 1:N], ", ")
    Core.eval(F, Meta.parse(names)); Core.eval(P, Meta.parse(names))
    b = twin ? "" : "\$(Expr(:meta, :facts_boundary));"
    Core.eval(P, Meta.parse("@eval @noinline hb(f, x, n) = ($b f(x, n))"))
    for j in 1:N; define(M, p, twin, j, body[j]); end
    hi > 0 && higher(M, p, hi)
    return M
end
function define(M, p, twin, j, body)
    pol = twin ? :P : p.pol[j]; m = getfield(M, pol == :F ? :F : :P)
    a = p.ann[j]; an = a == :inline ? "@inline" : a == :noinline ? "@noinline" : a == :fold ? "Base.@assume_effects :foldable" : ""
    occursin("BOX", body) && a == :fold && (an = "")
    Core.eval(m, Meta.parse(pol == :B ? "@eval $an g$j(x, n) = (\$(Expr(:meta, :facts_boundary)); $body)" : "$an g$j(x, n) = $body"))
end
# changes: 2 a more specific method of a plain higher-order function; 3 of the helper called at a value of no known type; 4 of the helper every body calls
higher(M, p, how) = Core.eval(M, Meta.parse(how == 2 ? "hc(f::typeof(g$(p.hi)), x, n) = (7, n)" : how == 3 ? "h(x::Int) = 100" : "wt(x::Tuple{Any}) = 50"))
norm(s) = replace(string(s), r"Main\.M\d+\.|M\d+\." => "", r"var\"#(g\d+|h[cib])\"" => s"\1", r"var\"[^\"]*\"" => "#")
const HAS = isdefined(Core, :implements)
fl(ci) = HAS ? ((ci.flags & 0x20) != 0) : false
function cis(M)
    out = Dict{Tuple{Int,String,Bool},Any}()
    ms = Any[(j, which(getfield(M, Symbol(:g, j)), (Any, Any))) for j in 1:N]
    append!(ms, [(90 + i, m) for (i, f) in enumerate((M.hc, M.hi, M.hb)) for m in methods(f) if m.sig <: Tuple{Any,Any,Any,Any} && m.nargs == 4 && m.sig == Tuple{typeof(f),Any,Any,Any}])
    for (j, m) in ms, mi in Base.specializations(m)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            if ci.owner === nothing && isdefined(ci, :rettype)
                k = (j, norm(mi.specTypes), fl(ci))
                (haskey(out, k) && out[k].max_world == typemax(UInt)) || (out[k] = ci)
            end
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
    out
end
val(f, x, n) = try Base.invokelatest(f, x, n) catch e; e isa StackOverflowError ? :so : Symbol(nameof(typeof(e))) end
entries(M) = [(j, x) for j in 1:N for x in (1, 2.0)]
vals(M) = [val(getfield(M, Symbol(:g, j)), x, 4) for (j, x) in entries(M)]
ask(M, j) = (f = getfield(M, Symbol(:g, j)); precompile(f, (Int, Int)); precompile(f, (Float64, Int)))
same(a, b) = isequal(a, b) && typeof(a) == typeof(b)
stat = Dict{Symbol,Int}(); add(k, n = 1) = (stat[k] = get(stat, k, 0) + n)
shown = Ref(0); say(xs...) = (shown[] += 1) <= 60 && println(xs...)
wide(a, b) = a == b ? :eq : a <: b ? :narrower : b <: a ? :wider : :other
for seed in parse(Int, ARGS[1]):parse(Int, ARGS[2])
    p = gen(seed); r = Xoshiro(seed + 10^6)
    ref = vals(mk(p, true)); add(:programs)
    alone = Dict{Any,Any}(); alltypes = Dict{Any,Set{String}}()
    try
        for j in 1:N
            M = mk(p, !MIXED); ask(M, j)
            for (k, ci) in cis(M); push!(get!(Set{String}, alltypes, k), norm(ci.rettype)); k[1] == j && (alone[k] = ci.rettype; add(:alone); println("A ", seed, " ", k, " ", norm(ci.rettype))); end
        end
        for o in 1:8
            M = mk(p, !MIXED)
            for j in randperm(r, N); ask(M, j); end
            for (k, ci) in cis(M); push!(get!(Set{String}, alltypes, k), norm(ci.rettype)); end
            v = vals(M); bad = findall(i -> !same(v[i], ref[i]), eachindex(ref)); add(:values, length(ref))
            isempty(bad) || (add(:wrongvalue, length(bad)); say("VALUE seed $seed order $o ", [(entries(M)[i], v[i], ref[i]) for i in bad[1:min(end, 3)]]))
            # a change
            before = cis(M); live = count(ci -> ci.max_world == typemax(UInt), values(before))
            how = mod1(o, 4); if how == 1
                b2 = copy(p.body); b2[p.ch] = p.alt[p.ch]; define(M, p, !MIXED, p.ch, b2[p.ch]); M2 = mk(p, true; body = b2)
            else
                higher(M, p, how); M2 = mk(p, true; hi = how)
            end
            ended = count(ci -> ci.max_world != typemax(UInt), values(before)); add(:live, live); add(:ended, ended)
            lv = [ci for ci in values(cis(M)) if ci.max_world == typemax(UInt) && isdefined(ci, :edges)]; dead = count(ci -> any(e -> e isa Core.CodeInstance && e.max_world != typemax(UInt), ci.edges), lv); add(:liveondead, dead); dead > 0 && say("DEADEDGE seed $seed order $o")
            v = vals(M); ref2 = vals(M2); bad = findall(i -> !same(v[i], ref2[i]), eachindex(ref2)); add(:changed, count(i -> !same(ref[i], ref2[i]), eachindex(ref)))
            isempty(bad) || (add(:stale, length(bad)); say("STALE seed $seed order $o ", [(entries(M)[i], v[i], ref2[i]) for i in bad[1:min(end, 3)]]))
        end
    catch e
        add(:error); say("ERROR seed $seed ", first(sprint(showerror, e, catch_backtrace()), 1500))
    end
    add(:instances, length(alltypes)); d = [k for (k, s) in alltypes if length(s) > 1]; add(:orderdep, length(d))
    isempty(d) || (add(:orderprog); say("ORDER seed $seed ", first(d), " ", collect(alltypes[first(d)])))
    println("STAT ", join(["$k=$v" for (k, v) in sort!(collect(stat); by = string)], " ")); empty!(stat); flush(stdout)
end
