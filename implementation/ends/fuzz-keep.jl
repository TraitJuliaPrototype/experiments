# fuzz-keep.jl: ../m510-review/fuzz.jl where no membership is taken back: every change is a "no" that becomes a "yes"    fuzz-keep.jl <seed> <steps>
# m510-review (E-895): a meet that rests on no membership, asked by its users. Random generic functions whose signatures apply bounded
# types to their variables, random callers of them, and a random history of memberships declared and taken back.    fuzz.jl <seed> <steps>
# After each step each caller compiled before is asked again, and its answer compared with that of
#   new:   the same caller, evaluated now;
#   copy:  a function with the same methods, defined now, called by a new caller (nothing compiled before it exists);
#   dyn:   the call made at run time only (`Base.invokelatest(g, vals...)`).
# Also: the meet of two types holds every value that is in both; a bound that fails raises after every step (no state is left).
using TraitWorld, Random; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
const SEED = parse(Int, ARGS[1]); const STEPS = parse(Int, ARGS[2]); const X = Xoshiro(SEED); pick(v) = rand(X, v); chance(p) = rand(X) < p
@trait Q; @trait R; @trait Q0 <: Q; @trait P{E}; @trait PB{E<:R}
struct H1; x::Int; end; struct H2; x::Int8; end; struct H3; x::Float64; end; struct HN; x::Int; end    # HN joins nothing
abstract type AS{T} end; struct Fi{T<:Q}; x::Int; end; struct Fx{T<:Q}; x::T; end; struct Fw{A,T<:Q}; x::Int; end; struct Fv{T<:Vector{<:Q}}; x::Int; end
struct Fr{T<:R}; x::Int; end; struct Fp{T<:P{Int}}; x::Int; end; struct Su{T<:Q} <: AS{T}; x::Int; end; struct No{T}; x::Union{Int,Fi{T}}; end; struct Tw{T<:Q,S<:R}; x::Int; end
const V = Vector
const PATS = ["Type{T}", "Type{T}", "Type{T}", "T", "T", "Fi{T}", "Fi{T}", "Fx{T}", "V{Fi{T}}", "Tuple{Fi{T},Int}", "Union{Nothing,Fi{T}}", "Type{Fi{T}}", "Fw{Int,T}", "Fv{V{T}}", "AS{T}", "Su{T}", "No{T}", "Fr{T}", "Fp{T}",
    "V{<:Fi{T}}", "V{T}", "Type{V{T}}", "Any", "Any", "Q", "R", "Int", "Fi", "AS", "Tw{T,T}", "V{<:Q}", "Type{<:Q}", "PB{T}", "P{T}", "Union{Fi{T},Fr{T}}", "Tuple{T,Fi{T}}", "Fi{<:T}", "Type{<:Fi{T}}"]
const BNDS = ["", "", "", "", "<:Q", "<:R", "<:Q0", "<:Union{Q,Int}", "<:Any", "<:V", "<:P{Int}"]
function methodtext()
    n = pick(1:3); as = [pick(PATS) for _ in 1:n]
    any(a -> occursin(r"\bT\b", a), as) || (as[1] = "Type{T}")
    (as, pick(BNDS), chance(0.12))
end
deftext(name, i, (as, b, va)) = string(name, "(", join(["x$j::$a" for (j, a) in enumerate(as)], ","), va ? "..." : "", ") where {T$b} = ($i, @isdefined(T) ? T : 0)")
const TYS = ["H1", "H1", "H2", "H3", "HN", "Int", "V{H1}", "V{H2}", "V{V{H1}}"]
valtext(T) = T == "Int" ? "1" : startswith(T, "V") ? "$T(undef,0)" : "$T(1)"
# the values: a source text, evaluated when a caller is asked; where it raises (a bound that fails now) a value made earlier stands in
const VALS = Dict("Type{T}" => ["T"], "T" => ["v"], "Fi{T}" => ["Fi{T}(1)"], "Fx{T}" => ["Fx{T}(v)"], "V{Fi{T}}" => ["Fi{T}[]"], "Tuple{Fi{T},Int}" => ["(Fi{T}(1),1)"], "Union{Nothing,Fi{T}}" => ["Fi{T}(1)", "nothing"], "Type{Fi{T}}" => ["Fi{T}"], "Fw{Int,T}" => ["Fw{Int,T}(1)"],
    "Fv{V{T}}" => ["Fv{V{T}}(1)"], "AS{T}" => ["Su{T}(1)"], "Su{T}" => ["Su{T}(1)"], "No{T}" => ["No{T}(1)"], "Fr{T}" => ["Fr{T}(1)"], "Fp{T}" => ["Fp{T}(1)"], "V{<:Fi{T}}" => ["Fi{T}[]"], "V{T}" => ["T[]"], "Type{V{T}}" => ["V{T}"], "Any" => ["v", "T", "Fi{T}(1)", "Fi{T}"], "Q" => ["v"], "R" => ["v"],
    "Int" => ["1"], "Fi" => ["Fi{T}(1)"], "AS" => ["Su{T}(1)"], "Tw{T,T}" => ["Tw{T,T}(1)"], "V{<:Q}" => ["T[]"], "Type{<:Q}" => ["T"], "PB{T}" => ["T[]"], "P{T}" => ["T[]"], "Union{Fi{T},Fr{T}}" => ["Fi{T}(1)", "Fr{T}(1)"], "Tuple{T,Fi{T}}" => ["(v,Fi{T}(1))"], "Fi{<:T}" => ["Fi{T}(1)"], "Type{<:Fi{T}}" => ["Fi{T}"])
argtext(p, T) = (t = pick(chance(0.9) ? VALS[p] : VALS[pick(PATS)]); replace(t, r"\bT\b" => T, r"\bv\b" => valtext(T)))
const DECL = haskey(ENV, "NODECL") ? [""] : ["", "", "", "", "", "", "::Union{Int,Fi,Fx,H1,H2,Fr,No,Su,Fw}", "::Union{AS,Vector,Fi,Type,H1}", "::Union{Type,Tuple,Fi,H1,Vector}"]
const LAST = Dict{String,Any}(); const BOX = Vector{Any}(undef, 3)
ev(s) = Core.eval(Main, Meta.parse(s))
value(s) = (try LAST[s] = Base.invokelatest(ev, s) catch; get(LAST, s, 2.0) end)
short(e) = e isa MethodError ? :MethodError : e isa TypeError ? :TypeError : e
norm(r) = r
ask(f, a...) = try Base.invokelatest(f, a...) catch e; e isa MethodError ? (Base.invokelatest(isambig, e) ? :ambiguous : :MethodError) : e isa TypeError ? :TypeError : (:error, first(sprint(showerror, e), 100)) end
isambig(e) = occursin("ambiguous", sprint(showerror, e))
struct Gf; name::String; ms::Vector{Any}; end; struct Call; g::Gf; src::String; vals::Vector{String}; old::Any; end
const GS = Gf[]; const CALLS = Call[]; const HIST = String[]; nbad = 0; nask = 0; ncopy = 0; const OTHER = Set{Any}(); const KIND = Dict{String,Int}()
function wrong(k, what...)
    global nbad += 1; KIND[k] = get(KIND, k, 0) + 1; nbad > 4 && return
    println("  WRONG ", k, " ", first(string(what...), 400)); nbad == 1 && foreach(h -> println("      ", h), HIST); flush(stdout)
end
function newgf()
    g = Gf("g$(length(GS) + 1)", [])
    for i in 1:pick(1:3); m = methodtext(); s = deftext(g.name, i, m); try ev(s); push!(g.ms, (i, m)); push!(HIST, s) catch; end; end
    isempty(g.ms) || push!(GS, g)
end
function newcall()
    g = pick(GS); _, m = pick(g.ms); n = length(m[1]); T0 = pick(TYS)
    vals = String[]; args = String[]
    for j in 1:n
        t = argtext(m[1][j], chance(0.95) ? T0 : pick(TYS))
        if t in TYS && chance(0.6) || t in ("1", "H1(1)", "H2(1)") && chance(0.4); push!(vals, t); push!(args, t)        # known to inference
        else; push!(vals, t); push!(args, "BOX[$j]" * pick(DECL)); end
    end
    s = "() -> NAME($(join(args, ",")))"
    c = Call(g, s, vals, ev(replace(s, "NAME" => g.name))); push!(CALLS, c); push!(HIST, "call $(length(CALLS)): $(replace(s, "NAME" => g.name)) at $(join(vals, "; "))"); check(c, length(CALLS))
end
function check(c, k)
    vs = Any[value(v) for v in c.vals]; for (j, v) in enumerate(vs); BOX[j] = v; end
    o = ask(c.old); n = ask(ev(replace(c.src, "NAME" => c.g.name)))
    global nask += 1; a = n isa Tuple && n[1] isa Int ? "applied" : string(n isa Tuple ? :other : n); KIND[a] = get(KIND, a, 0) + 1
    n isa Tuple && !(n[1] isa Int) && !(n in OTHER) && (push!(OTHER, n); println("  other ", n))
    isequal(o, n) || wrong("old", "call $k: old $o, new $n")
    if chance(0.3)
        global ncopy += 1; name = "c$(ncopy)"; for (i, m) in c.g.ms; ev(deftext(name, i, m)); end
        y = ask(ev(replace(c.src, "NAME" => name))); isequal(n, y) || wrong("copy", "call $k: new $n, a copy defined now $y")
        all(v -> !occursin("::", v), [c.src]) && (d = ask(ev(c.g.name), vs...); isequal(d, n) || wrong("dyn", "call $k: new $n, at run time $d"))
    end
end
const MEMS = ["Q H1", "Q H1", "Q H2", "Q0 H1", "Q0 H3", "Q V{T} where {T<:R}", "R H1", "R H2", "R V{T} where {T<:Q}", "P{Int} H1", "P{Int} H2", "P{T} V{T} where {T}", "Q PB", "PB{T} V{T} where {T}", "Q Fi{T} where {T<:Q}", "R Q", "Q Int", "R Int", "Q Tuple{Q,Int}", "R H3"]
const IN = Set{String}()
function step()
    m = pick(MEMS)
    if m in IN; return false
    else; any(o -> o != m && startswith(o, "P{") && startswith(m, "P{T}"), IN) && return false
        r = ask(() -> (ev("@implement $m"); :ok)); r === :ok && (push!(IN, m); push!(HIST, "@implement $m")); end
    r === :ok
end
const GROUND = ["H1", "H2", "Q", "R", "Any", "Fi", "AS", "V{<:Q}", "V{T} where {T<:R}", "Fi{T} where {T<:Q}", "Tuple{Type{T},Fi{T}} where {T}", "Tuple{Type{H1},Any}", "Tuple{Any,Fi{<:Q}}", "Tuple{T,Fi{T}} where {T}", "Tuple{H1,Any}", "Tuple{Type{T},V{Fi{T}}} where {T}", "Tuple{Type{H2},Union{Nothing,V}}",
    "Tuple{Type{T},T} where {T<:Q}", "Tuple{Type{V{T}},Fi{V{T}}} where {T}", "Tuple{Type{<:V},Any}", "Tuple{Type{T},Tw{T,S}} where {T,S<:R}", "Tuple{T,AS{T}} where {T}", "Tuple{Any,Su}", "Tuple{Q,AS{<:R}}", "Tuple{Type{T},No{T}} where {T}", "Tuple{Type{H1},No}"]
function meets()
    a, b = pick(GROUND), pick(GROUND); A, B = ev(a), ev(b); I = typeintersect(A, B); J = typeintersect(B, A)
    for T in ("H1", "H2", "V{H1}"), s in ("$(valtext(T))", "Fi{$T}(1)", "($T,Fi{$T}(1))", "($(valtext(T)),Fi{$T}(1))", "($T,Fi{$T}[])", "($T,$(valtext(T)))", "($T,Tw{$T,$T}(1))", "($(valtext(T)),Su{$T}(1))", "($T,No{$T}(1))", "$T(undef,0)")
        v = try ev(s) catch; get(LAST, s, continue) end; LAST[s] = v
        (v isa A && v isa B) || continue
        v isa I || wrong("meet", "$s is in $a and in $b, not in their meet $I"); v isa J || wrong("meet", "$s is in $b and in $a, not in their meet $J")
        get!(KIND, "values in a meet", 0); KIND["values in a meet"] += 1
    end
end
for _ in 1:12; newgf(); end
for _ in 1:20; newcall(); end
for i in 1:STEPS
    chance(0.75) ? step() : chance(0.4) ? newgf() : newcall()
    for (k, c) in enumerate(CALLS); check(c, k); end
    for _ in 1:15; meets(); end
    for s in ("Fi{HN}", "V{Fi{HN}}", "No{HN}", "() -> Fi{HN}"); r = ask(() -> (f = ev(s); f isa Function ? Base.invokelatest(f) : f)); r === :TypeError || wrong("state", s, " ", r); end
end
println("seed $SEED asked $nask copies $ncopy memberships at the end $(length(IN)) ", join(["$k $v" for (k, v) in sort!(collect(KIND))], ", "), " wrong $nbad ", nbad == 0 ? "right" : "WRONG")
