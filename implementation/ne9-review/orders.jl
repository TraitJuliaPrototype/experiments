# the recheck of 4cdd2d5 (E-841): random call graphs of the module's own functions with constants, some of them with cycles.
# (a) order: an entry's verdict checked alone (a fresh owner) against its verdict among the others, in three orders;
# (b) kept: the checks' kept questions asked again after a later method of the other owner's, against a fresh check.
#     orders.jl <part> <programs>
using TraitWorld
const B = TraitWorld.Bounds
import Random
part, count_ = parse.(Int, ARGS[1:2]); rng = Random.MersenneTwister(100 + part)
CHANGES = ["low(x::Int) = bad(x)", "low(x::Float64) = bad(x)", "two(x::Int, y) = bad(x)", "Tag(::Val{:a}) = \"s\"", "const G = \"s\"", "bad(x::Int) = 1", "sink(x::Int) = bad(x)"]
DEP = """
bad(x::String) = 1; low(x) = 1; two(x, y) = 1; sink(x) = 1; Tag(::Val) = 1; const G = 1
struct H; end; const hh = H()
const REF = Ref{Any}(:q); many(x::Int) = low(x); many(x::Float64) = low(x); many(x::Symbol) = 1; many(x::Char) = 1; many(x::Bool) = 1; many(x::Tuple) = two(x[1], x[2]); many(x::Val) = Tag(x); many(x::String) = low2(G)
Base.@constprop :aggressive kk(s::Symbol, i) = (many(s === :a ? i : s === :b ? float(i) : s === :c ? (i, s) : s === :d ? "g" : s === :e ? Val(:a) : REF[]); 1)
low2(x::Int) = 1; low2(x) = bad(1)
Base.@constprop :aggressive kt(t::Tuple{Symbol,Int}) = kk(t[1], t[2])
Base.@constprop :aggressive kw(i; s::Symbol = :z) = kk(s, i)
# (as methods of Julia's functions: a call of an unchecked package's own function is an obligation no check discharges)
Base.@constprop :aggressive Base.getindex(::H, s::Symbol, i) = kk(s, i); Base.@constprop :aggressive Base.circshift(::H, t::Tuple{Symbol,Int}) = kt(t); Base.@constprop :aggressive Base.sortperm(::H, i; s::Symbol = :z) = kw(i; s)
"""
pick(v) = v[rand(rng, 1:length(v))]
sarg() = pick(["s", "s", ":a", ":b", ":c", ":d", ":e", ":z"])
function body(i, n, cyc)
    st = String[]
    for _ in 1:rand(rng, 1:3)
        a = sarg()
        k = rand(rng, 1:12)
        j = cyc ? rand(rng, 1:n) : i < n ? rand(rng, i+1:n) : 0
        back = j <= i
        call = j == 0 ? "$(D[]).hh[$a, x]" : back ? "(x > 0 ? f$j($a, x - 1) : 0)" : "f$j($a, x)"
        push!(st, k <= 4 ? "y += $call" :
            k == 5 ? "y += $(D[]).hh[$a, x]" : k == 6 ? "y += circshift($(D[]).hh, ($a, x))" : k == 7 ? "y += sortperm($(D[]).hh, x; s = $a)" :
            k == 8 ? "if x > $(rand(rng, 1:3)); y += $call; end" : k == 9 ? "y += invoke(getindex, Tuple{$(D[]).H,Symbol,Any}, $(D[]).hh, $a, x)" :
            k == 10 ? "for i in 1:x; y += $call; end" : k == 11 ? "y += (() -> $call)()" : "t = ($a, x); y += $(D[]).hh[t[1], t[2]]")
    end
    return join(st, "; ")
end
const D = Ref("")
verd(M, es; keep = nothing) = (ms = Method[only(methods(Base.invokelatest(getglobal, M, s))) for s in es];
    r = Base.invokelatest(B.check_bounds, M; ms, root = M, keep, take = false); Dict{Symbol,Symbol}(v.method.name => v.verdict for v in r.verdicts))
np = nord = nordc = nkept = nheld = nend = nover = nkeptc = nent = npass = 0
for q in 1:count_
    cyc = rand(rng) < 0.4; n = rand(rng, 2:6)
    D[] = "Dep$q"; pre = pick(["", CHANGES...])
    Dm = Core.eval(Main, :(module $(Symbol(:Dep, q)) end)); include_string(Dm, DEP); isempty(pre) || include_string(Dm, pre)
    fs = ["f$i(s::Symbol, x::Int)::Int = (y = 0; $(body(i, n, cyc)); y)" for i in 1:n]
    es = ["e$i(x::Int)::Int = f$(rand(rng, 1:n))($(pick([":a", ":b", ":c", ":d", ":e", ":z"])), x)" for i in 1:3]
    src = join([fs; es], "\n")
    M = Core.eval(Main, :(module $(Symbol(:P, q)) end)); Core.eval(M, :(using TraitWorld)); Core.eval(M, :(using ..Main: $(Symbol(:Dep, q)))); Core.eval(M, :(@trait_module)); include_string(M, src)
    names_ = Symbol[Symbol(:f, i) for i in 1:n if rand(rng) < 0.6]; append!(names_, [:e1, :e2, :e3])
    alone = Dict{Symbol,Symbol}()
    for s in names_; Base.invokelatest(B.reset!); merge!(alone, verd(M, [s])); global nent += 1; global npass += alone[s] === :pass; end
    for o in 1:3
        ord = o == 1 ? names_ : Random.shuffle(rng, names_)
        Base.invokelatest(B.reset!); r = verd(M, ord)
        for s in names_
            r[s] === alone[s] && continue
            cyc ? (global nordc += 1) : (global nord += 1)
            println("ORDER ", cyc ? "cycle " : "", s, " alone ", alone[s], ", in ", ord, " ", r[s], "\n", replace(src, "\n" => "\n    "))
        end
    end
    global np += 1
    # what passes, kept; then a later method of the other owner's
    good = Symbol[s for s in Random.shuffle(rng, names_) if alone[s] === :pass]
    isempty(good) && continue
    Base.invokelatest(B.reset!); K = Base.invokelatest(B.Kept); r = verd(M, good; keep = K)
    length(K.entries) == length(good) || continue
    chg = pick(["low(x::Int) = bad(x)", "low(x::Float64) = bad(x)", "two(x::Int, y) = bad(x)", "Tag(::Val{:a}) = bad(1)", "const G = \"s\""]); global nkept += 1
    include_string(Dm, chg)
    ended = Set{Symbol}(e.method.name for e in Base.invokelatest(B.ended_entries, K))
    fresh = Dict{Symbol,Symbol}(); for s in good; Base.invokelatest(B.reset!); merge!(fresh, verd(M, [s])); end
    for s in good
        if fresh[s] !== :pass
            s in ended ? (global nend += 1) : (cyc ? (global nkeptc += 1) : (global nheld += 1); println("HELD WRONGLY ", cyc ? "cycle " : "", s, " fresh ", fresh[s], " after ", chg, ", order ", good, "\n", replace(src, "\n" => "\n    ")))
        elseif s in ended
            global nover += 1
        end
    end
end
println("orders $part: $np programs, entries $npass pass of $nent; order differs $nord, with cycles $nordc; kept $nkept: ended rightly $nend, HELD WRONGLY $nheld, with cycles $nkeptc; ended though right $nover")
