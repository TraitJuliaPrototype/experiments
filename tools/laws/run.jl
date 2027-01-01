# The checker: draws worlds, has the build under test (worker.jl, a process of its own) answer, judges, makes violations small, compares
# them with expected.jl, and runs each once more in a fresh process. Runs on any Julia; laws.sh starts it.      See README.md.
using Random, Serialization
foreach(f -> include(joinpath(@__DIR__, f)), ("gen.jl", "laws.jl", "reduce.jl"))
opt(n, d) = (i = findfirst(==("--$n"), ARGS); i === nothing ? d : ARGS[i+1]); flag(n) = "--$n" in ARGS
const JULIA = opt("julia", ""); const LIB = opt("lib", ""); const SEED = parse(Int, opt("seed", "1")); const JOBS = parse(Int, opt("jobs", "8")); const TIME = parse(Float64, opt("time", "60"))
const WORLDS = parse(Int, opt("worlds", "1000000000")); const TRAITS = !flag("plain"); const OUT = opt("out", mktempdir()); const ONLY = opt("law", ""); const ONE = opt("case", ""); const RECORD = opt("record", ""); const UNTIL = opt("until", ""); const AGAINST = opt("against", ""); const LIB2 = opt("lib2", LIB)
const FACTS = flag("all") ? `--compile-by-facts=all` : ``; const KEEP = parse(Int, opt("keep", "30")); mkpath(OUT)
const CMD = `$JULIA --startup-file=no $FACTS $(LIB == "" ? String[] : ["--project=$LIB"])`
const CMD2 = addenv(`$AGAINST --startup-file=no $FACTS $(LIB2 == "" ? String[] : ["--project=$LIB2"])`, "JULIA_DEPOT_PATH" => get(ENV, "LAWS_DEPOT2", ""))      # the other build of a comparison
BUILD.traits = TRAITS
const T0 = time(); left() = TIME - (time() - T0)

# -- the worker's pipe
const CONTROL = opt("control", ""); const PLAINCMD = `$CONTROL --startup-file=no`      # v1.13.2, asked each violation with no trait in it
const SHARED = mktempdir(isdir("/dev/shm") ? "/dev/shm" : tempdir(); prefix = "laws-")      # (removed when this process ends)
mutable struct Worker; id::Int; p::Any; killed::Bool; prog::String; starts::Int; end
Worker(id) = Worker(id, nothing, false, joinpath(SHARED, "at-$id"), 0)
function start!(w)
    w.starts += 1; write(w.prog, zeros(Int32, 4))
    c = w.id < 0; w.p = open(pipeline(`$(c ? PLAINCMD : AGAINST != "" && iseven(w.id) ? CMD2 : CMD) $(joinpath(@__DIR__, "worker.jl")) $(TRAITS && !c ? "traits" : "plain") $(w.prog)`; stderr = joinpath(OUT, "err-$SEED-$(w.id)"), append = true), "r+")
    d = endswith(readline(w.p), "true"); c || (BUILD.declared = d); nothing
end
stop!(w) = (w.p === nothing || (kill(w.p, Base.SIGKILL); wait(w.p)); w.p = nothing)
const SPENT = Dict{String,Vector{Float64}}(); spent(k, t) = (v = get!(SPENT, k, [0.0, 0.0]); v[1] += t; v[2] += 1)
"One request: the answer, `:hang` after `limit` seconds, or `:crash`."
function request(w, s, limit)
    w.p === nothing && (start!(w); limit += 40); w.killed = false; p = w.p; println(p, s); flush(p)
    t = Timer(_ -> (w.killed = true; kill(p, Base.SIGKILL)), limit); r = try readline(p; keep = true) catch; "" end; close(t)
    endswith(r, '\n') && return chomp(r)
    w.p = nothing; w.killed ? :hang : :crash
end
runsteps(w, steps, limit) = (r = request(w, "run\x1d" * join((string(k === :do ? "D " : k === :ask ? "A " : string(k, " "), x) for (k, x) in steps), '\x1e'), limit); r isa Symbol ? r : String.(split(r, '\x1e'; keepempty = false)))
"The answers of a case's programs, or `nothing` where a declaration is refused."
function answers(ws, c; limit = 4.0)
    out = Any[]
    for (k, s) in enumerate(script(c)); a = runsteps(ws[min(k, length(ws))], s, limit); a isa Vector && any(startswith("ERROR"), a) && return nothing; push!(out, a); end
    out
end
"Whether v1.13.2 breaks the law too, at the case with no trait in it, its memberships declared or left out."
plains(ws, c) = plains(ws, c, true) || (!isempty(c.hist) && !endswith(c.law, "0") && plains(ws, c, false))
function plains(ws, c, members)
    x = analog(c, members); x === nothing && return false; o = (BUILD.traits, BUILD.declared); (BUILD.traits, BUILD.declared) = (false, false); s = script(x); (BUILD.traits, BUILD.declared) = o
    a = runsteps(ws[3], s[1], 4.0); a isa Symbol ? x.law in DIES : !any(startswith("ERROR"), a) && broken(x, Any[a])
end
const DIES = ("answers", "L4.old", "L4.ref")      # the laws that a session's end, or an answer that never comes, breaks
isbroken(c, a) = a !== nothing && (any(x -> x isa Symbol, a) ? c.law in DIES : broken(c, a))

# -- what was found
struct Hit; world::Int; case::Case; end
const HITS = Dict{String,Vector{Hit}}(); const RAW = Dict{String,Int}(); const IN = Dict{String,Set{Int}}(); const ASKED = Ref(0); const DONE = Ref(0); const UNMADE = Ref(0); const NOTES = String[]; const NEXT = Ref(0); const FIRST = Dict{String,Int}(); const ASKEDAT = Dict{Int,Int}()
function hit!(i, c::Case)
    inforce(c.hist) === nothing && return      # (a removal was refused, and the membership declared again)
    push!(get!(IN, c.law, Set{Int}()), i); FIRST[c.law] = min(get(FIRST, c.law, typemax(Int)), i); v = get!(HITS, c.law, Hit[]); push!(v, Hit(i, c))
end
function pool(r, w)
    ts = Any[d.name for d in w.decs]; add(t) = (t in ts || push!(ts, t); findfirst(==(t), ts)); spell = Tuple{Int,Int}[]; part = Tuple{Int,Int}[]
    for d in withpars(w), _ in 1:3; t = app(r, w, d, 1, Symbol[]); i = add(t); for p in partials(w, t); chance(r, 0.6) && push!(part, (i, add(p))); end; end
    for _ in 1:12; add(gent(r, w, rand(r, 1:3))); end
    for _ in 1:14; add(widen(r, w, pick(r, ts))); end
    for _ in 1:2; d = pick(r, w.decs); isempty(d.pars) || continue; t = pick(r, Any[d.name, d.name, curly(:Vector, d.name), curly(:Tuple, d.name), app(r, w, pick(r, w.decs), 1, Symbol[])]); add(t); add(replaceall(t, d.name, curly(:Union, d.name, under(r, w, d.name, 1)))); end      # one type by the one relation, two by the other
    for _ in 1:10; t = pick(r, ts); s = respellings(w, t); isempty(s) || push!(spell, (findfirst(==(t), ts), add(pick(r, s)))); end
    ts, spell, part, unique(Any[genval(r, w) for _ in 1:14])
end
const STAGE = Dict(1 => :sub, 2 => :decl, 3 => :same, 4 => :isa, 5 => :join, 6 => :inter, 7 => :hash, 8 => :promote, 9 => :tmerge, 10 => :map, 11 => :type, 12 => :vec)
"All laws of one world at once, over its types and values."
function static!(ws, i, r, w)
    ts, spell, part, vs = pool(r, w); J(v) = join(v, '\x1e'); pr(v) = J(("$a,$b" for (a, b) in v)); nv = length(vs); arg(k) = k <= nv ? vs[k] : ts[k-nv]
    q = join(["bulk", J(l for d in w.decs for l in text(d)), J(text.(w.mems)), J(deltext.(w.mems)), J(ts), J(vs), pr(spell), pr(part)], '\x1d')
    a = request(ws[1], q, 8.0); add(k) = (:add, k); del(k) = (:del, k)
    if a isa Symbol
        x = zeros(Int32, 4); open(f -> read!(f, x), ws[1].prog); g, s = divrem(x[1], 100); q = get(STAGE, s, :none); n = length(w.mems)
        q === :none && (push!(NOTES, "world $i: $a at no question"); return)
        args = s == 4 ? Any[arg(x[2]), ts[x[3]]] : s == 10 ? Any[vs[x[2]], vs[x[3]]] : Any[ts[x[2]], ts[x[3]]]; q === :vec && pop!(args); h = g == 0 ? [] : g == 1 ? add.(1:n) : vcat(add.(1:n), del.(n:-1:1))
        return hit!(i, Case("answers", w, h, args, q, g == 3 ? :kept : :none, 0))
    end
    s, v, n, asked = split(a, '\x1d'); ASKED[] += parse(Int, asked); ASKEDAT[i] = parse(Int, asked); startswith(s, "ERROR") && (UNMADE[] += 1)
    (x = findfirst(" REFUSED ", s)) === nothing || (push!(NOTES, "world $i: a removal is refused: $(s[x[end]+1:end])"); s = s[1:x[1]-1])
    acc = startswith(s, "acc ") ? parse.(Int, split(s[5:end], ','; keepempty = false)) : Int[]; A = add.(acc); back = vcat(A, del.(reverse(acc)))
    for kv in split(n, '\x1e'; keepempty = false); k, m = split(kv, '='); k = replace(k, "kept:" => "", ".vec" => "", ".inter" => "", r"^(L3\.\w+)\..*" => s"\1"); RAW[k] = get(RAW, k, 0) + parse(Int, m); end
    for l in split(v, '\x1e'; keepempty = false)
        f = split(l, ' '); law = String(f[1]); ix = parse.(Int, f[2:end]); kept = startswith(law, "kept:"); law = replace(law, "kept:" => "")
        if law == "L7.world"; c = Case(law, w, A, Any[ts[k] for k in ix], :join, :none, 0)
        elseif startswith(law, "L3"); _, e, k = split(law, '.'); k = Symbol(k); c = Case("L3.$e", w, e == "grow" ? A : back, k === :isa ? Any[arg(ix[1]), ts[ix[2]]] : Any[ts[k] for k in ix], k, e == "back" ? :asked : :none, 0)
        elseif law in ("L1.value", "L1.meet", "L2.holds", "L1.typeof"); c = Case(law, w, kept ? back : A, Any[arg(ix[1]), (ts[k] for k in ix[2:end])...])
        elseif law == "answers.vec"; law = "answers"; c = Case(law, w, kept ? back : A, Any[ts[ix[1]]], :vec, :none, 0)
        elseif law == "answers.inter"; law = "answers"; c = Case(law, w, kept ? back : A, Any[ts[k] for k in ix], :inter, :none, 0)
        elseif law == "L7.map"; c = Case(law, w, A, Any[vs[k] for k in ix])
        else; c = Case(law, w, kept ? back : A, Any[ts[k] for k in ix]); end
        hit!(i, kept ? with(c; form = :kept) : c)
    end
end
const RELS = Any[:(Tuple{Type{T},T} where T), :(Tuple{Type{T},T} where T), :(Tuple{Type{T},Vector{T}} where T), :(Tuple{T,Vector{T}} where T), :(Tuple{Vector{T},T} where T), :(Tuple{Type{T},Type{T}} where T), :(Tuple{Vector{T},Vector{<:T}} where T), :(Tuple{Type{<:T},T} where T), :(Tuple{Type{Vector{T}},T} where T)]
function question(r, w, ts, vs)
    # half of the questions are about a membership of the world: the trait, or a type over it, and a value of the member
    if !isempty(w.mems) && chance(r, 0.5)
        m = pick(r, w.mems); S = m.member; for p in m.pars; S = subst(S, Dict{Symbol,Any}(p.name => p.ub === nothing ? pick(r, Any[:Int, :S]) : under(r, w, p.ub, 1))); end; X = bare(m.trait); chance(r, 0.25) && (u = ups(r, w, X); isempty(u) || (X = pick(r, u)))
        val = S isa Expr && S.args[1] === :Type ? S.args[2] : S === :Int ? 1 : S isa Expr && S.args[1] === :Tuple ? Expr(:tuple, (Expr(:call, a) for a in S.args[2:end])...) : Expr(:call, S); chance(r, 0.35) && val isa Expr && (val = known(r, w, val))
        return pick(r, Any[(:isa, Any[val, X]), (:sub, Any[S, X]), (:assert, Any[val, X]), (:convert, Any[X, val]), (:sub, Any[curly(:Vector, S), curly(:Vector, Expr(:<:, X))]), (:join, Any[S, X]),
            (:call, Any[curly(:Tuple, X), val]), (:call, Any[pick(r, RELS[1:2]), X, val]), (:call, Any[:(Tuple{Type{T},Vector{T}} where T), X, Expr(:call, curly(:Vector, S))]), (:call, Any[:(Tuple{Vector{T},T} where T), Expr(:call, curly(:Vector, X)), val]), (:call, Any[Expr(:where, :(Tuple{T,T}), Expr(:<:, :T, X)), val, val]), (:applicable, Any[RELS[1], X, val]),
            (isempty(withpars(w)) ? (:sub, Any[S, X]) : (:app, Any[app(r, w, pick(r, withpars(w)), 1, Symbol[])])), isempty(withpars(w)) ? (:sub, Any[S, X]) : (:app, Any[(d = pick(r, withpars(w)); curly(d.name, (p.ub === nothing ? S : under(r, w, subst(p.ub, Dict{Symbol,Any}(d.pars[1].name => S)), 1) for p in d.pars)...))])])
    end
    t() = pick(r, ts); v() = (x = chance(r, 0.15) ? t() : pick(r, vs); chance(r, isvalue(x) ? 0.35 : 0.7) ? known(r, w, x) : x); q = pick(r, [:isa, :sub, :app, :app, :call, :call, :call, :applicable, :convert, :assert, :map, :meet, :join, :type, :eq])
    q === :isa || q === :assert ? (q, Any[v(), t()]) : q === :app ? (q, Any[(ds = withpars(w); isempty(ds) ? t() : app(r, w, pick(r, ds), 1, Symbol[]))]) : q === :convert ? (q, Any[t(), v()]) : q === :map ? (q, Any[v(), v()]) : q === :meet ? (q, Any[v(), t(), t()]) :
    !(q in (:call, :applicable)) ? (q, Any[t(), t()]) : chance(r, 0.4) ? (n = rand(r, 1:2); (q, Any[curly(:Tuple, (t() for _ in 1:n)...), ((chance(r, 0.25) ? t() : v()) for _ in 1:n)...])) :
    (s = pick(r, RELS); chance(r, 0.3) && (s = Expr(:where, s.args[1], parx(Par(:T, nothing, pick(r, [d.name for d in w.decs if d.kind !== :struct]))))); a(x) = x === :T ? v() : x.args[1] === :Type ? (x.args[2] isa Expr && x.args[2].head === :curly ? curly(:Vector, t()) : t()) : Expr(:call, curly(:Vector, t())); (q, Any[s, map(a, s.args[1].args[2:end])...]))
end
gname(x, g) = subst(x, Dict{Symbol,Any}(:g => g))
"Old code, new code and fresh questions beside a random history of memberships; then the same questions in another process that has only the memberships in force."
function timed!(ws, i, r, w)
    ts, _, _, vs = pool(r, w); n = length(w.mems); h = Tuple{Symbol,Int}[]; f = Int[]
    while n > 0 && length(h) < 2n + 1 && length(h) < 7; o = setdiff(1:n, f); e = !isempty(o) && (isempty(f) || chance(r, 0.55)) ? (:add, pick(r, o)) : (:del, pick(r, f)); push!(h, e); f = inforce(h); end
    qs = [question(r, w, ts, vs) for _ in 1:12]; form = [pick(r, [:lit, :arg, :ref, :sig, :warm]) for _ in qs]; mid = rand(r, 0:max(length(h)-1, 0))
    base = Any[(:do, l) for d in w.decs for l in text(d)]; for (k, (q, a)) in enumerate(qs); q in (:call, :applicable) && append!(base, Any[(:O, replace(l, "g(" => "g$k("; count = 1)) for l in methodlines2(a[1])]); end
    fr = Any[(:ask, gname(QUESTIONS[q](a...), Symbol(:g, k))) for (k, (q, a)) in enumerate(qs)]
    fn(c, k) = compiled(Case("L4.old", w, h, qs[k][2], qs[k][1], form[k], 0), Symbol(:f, k, :_, c), Symbol(:g, k)); def(c, k) = (u = warmup(Case("L4.old", w, h, qs[k][2], qs[k][1], form[k], 0), Symbol(:f, k, :_, c)); u === nothing ? [(:O, fn(c, k)[1])] : [(:O, fn(c, k)[1]), (:O, u)]); defs(c) = reduce(vcat, [def(c, k) for k in K]); call(c, k) = (:ask, fn(c, k)[2]); K = eachindex(qs)
    st = vcat(base, defs(0), Any[call(0, k) for k in K], fr)
    for (s, e) in enumerate(h); push!(st, (:M, hist(Case("", w, [e], []))[1])); s == mid && append!(st, defs(1)); append!(st, Any[call(0, k) for k in K]); s >= mid && mid > 0 && append!(st, Any[call(1, k) for k in K]); append!(st, fr); end
    place(w) = (x = zeros(Int32, 4); open(f -> read!(f, x), w.prog); x[1] - 1000)
    "The case of a session that ends, or hangs, at the step `p` of `st`: old code, or the question itself."
    function died(st, p, law)
        1 <= p <= length(st) || return push!(NOTES, "world $i: a session died at no step"); did = Tuple{Symbol,Int}[]; for (k, x) in st[1:p], e in h; k === :M && x == hist(Case("", w, [e], []))[1] && !(e in did && count(==(e), did) >= count(==(e), h)) && (push!(did, e); break); end
        inforce(did) === nothing && return push!(NOTES, "world $i: a session died in a history that cannot be repeated"); m = match(r"^(f|g)?(\d+)?(?:_([01]))?\(", string(st[p][2]))
        m !== nothing && m[1] == "f" && return hit!(i, Case("L4.old", w, did, qs[parse(Int, m[2])][2], qs[parse(Int, m[2])][1], form[parse(Int, m[2])], m[3] == "0" ? 0 : min(mid, length(did))))
        k = findfirst(x -> x == st[p], fr); k === nothing ? push!(NOTES, "world $i: a session died at $(st[p])") : hit!(i, Case(law, w, did, qs[k][2], qs[k][1], :asked, 0))
    end
    a = runsteps(ws[1], st, 30.0); a isa Symbol && return died(st, place(ws[1]), "L4.ref"); isempty(a) && return push!(NOTES, "world $i: no answers: " * join((string(k, " ", x) for (k, x) in st), "; ")); startswith(a[1], "ERROR") && return (UNMADE[] += 1); ASKED[] += length(a); ASKEDAT[i] = length(a)
    p = 0; tk(m) = (x = a[p+1:p+m]; p += m; x); hh = Tuple{Symbol,Int}[]; at1 = 0; K0 = length(K); fresh_ = String[]; where_ = Int[]; bad = Set{Int}()
    for s in 0:length(h)
        s > 0 && tk(1)[1] == "ok" && push!(hh, h[s]); s == mid && (at1 = length(hh)); o0 = tk(K0); o1 = s >= mid && mid > 0 ? tk(K0) : nothing; fresh_ = tk(K0)
        for k in K, (o, d) in ((o0, 0), (o1, at1)); (o === nothing || k in bad || !differ(form[k], o[k], fresh_[k]) || any(startswith("raises UndefVar"), (o[k], fresh_[k]))) && continue; push!(bad, k); RAW["L4.old"] = get(RAW, "L4.old", 0) + 1; hit!(i, Case("L4.old", w, copy(hh), qs[k][2], qs[k][1], form[k], d)); end
    end
    f = inforce(hh); (f === nothing || isempty(hh)) && return
    b = runsteps(ws[2], vcat(base, Any[(:do, text(w.mems[m])) for m in f], fr), 30.0); b isa Symbol && return push!(NOTES, "world $i: $b in the fresh session"); startswith(get(b, 1, "ERROR"), "ERROR") && return push!(NOTES, "world $i, fresh: $(get(b, 1, ""))")
    for k in K; (b[k] == fresh_[k] || startswith(b[k], "raises UndefVar")) && continue; RAW["L4.ref"] = get(RAW, "L4.ref", 0) + 1; hit!(i, Case("L4.ref", w, copy(hh), qs[k][2], qs[k][1], :asked, 0)); end
end
function world!(ws, i)
    r = Xoshiro(hash((SEED, i))); w = genworld(r, TRAITS); DONE[] += 1; t = time(); h = i % 3 == 0
    h ? timed!(ws, i, r, w) : static!(ws, i, r, w); spent(h ? "histories" : "worlds", time() - t)
end

# -- the run
struct Small; case::Case; ans::Any; world::Int; plain::Bool; steps::Int; end
const SMALL = Dict{String,Vector{Small}}()
const LOOKED = Dict{String,Vector{Int}}(); const PLAINKEEP = TRAITS ? 2 : 1000000
function small!(ws, h; stop = () -> false)
    l = h.case.law; a = answers(ws, h.case; limit = 10.0); n = get!(LOOKED, l, [0, 0, 0])
    if h.case.law == "L4.old" && !isempty(h.case.hist)      # a fault that needs no history is asked without it
        x = with(h.case; hist = Tuple{Symbol,Int}[], at = 0); b = answers(ws, x); isbroken(x, b) && ((h, a) = (Hit(h.world, x), b))
    end
    isbroken(h.case, a) || (n[3] += 1; return push!(NOTES, "world $(h.world): $l is not broken when asked alone: " * replace(key(h.case), '\n' => "; ") * " => $a"))
    pl = plains(ws, h.case); n[pl ? 1 : 2] += 1; pl && n[1] > PLAINKEEP && UNTIL == "" && return
    # a smaller case stays plain Julia's, or ours; only where an intersection of traits is left out, which v1.13.2 cannot be asked, may it turn out plain Julia's
    met = any(a -> anywhere(all_, a), h.case.args)
    function test(x); isbroken(x, answers(ws, x)) || return false; p = plains(ws, x); m = any(a -> anywhere(all_, a), x.args); (p == pl || met && !m) || return false; pl = p; met = m; true; end
    c, k = shrink(h.case, test; stop); d = rename(c); test(d) && (c = d); b = answers(ws, c); isbroken(c, b) || return; s = Small(c, b, h.world, pl, k); push!(get!(SMALL, (pl ? "plain " : "") * c.law * "\n" * key(c), Small[]), s); s
end
"The hits to make small: of each law the smallest, from different worlds first, the laws by turns."
function plan()
    q = Vector{Hit}[]
    for (l, v) in sort!(collect(HITS); by = first); ONLY == "" || startswith(l, ONLY) || continue
        z = sort!([(size_(h.case), h.world, h) for h in v]; by = x -> (x[1], x[2])); seen = Set{Int}(); a = Hit[]; b = Hit[]
        for (_, i, h) in z; push!(i in seen ? b : a, h); push!(seen, i); end; push!(q, first(vcat(a, b), KEEP))
    end
    Hit[v[k] for k in 1:KEEP for v in q if k <= length(v)]
end
"A program alone in a fresh process: the lines it prints, `:hang` or `:crash`."
function alone(cmd, f, text, limit = 60)
    write(f, text); o = IOBuffer(); p = run(pipeline(ignorestatus(`timeout -s KILL $limit $cmd $f`); stdout = o, stderr = devnull)); success(p) ? String.(split(chomp(String(take!(o))), '\n')) : p.termsignal == 9 || p.exitcode == 137 ? :hang : :crash
end
"Whether v1.13.2 breaks the law in a fresh process: in a long session its own answers may differ."
function alsoplain(s::Small, k)
    for m in (true, false); x = analog(s.case, m); x === nothing && return false; o = (BUILD.traits, BUILD.declared); (BUILD.traits, BUILD.declared) = (false, false); t = program(x); (BUILD.traits, BUILD.declared) = o
        a = alone(PLAINCMD, joinpath(OUT, "control-$SEED-$k-$m.jl"), t); a isa Vector && length(a) == length(s.ans[1]) && broken(x, Any[a]) && return true; end
    false
end
"The program alone in a fresh process: whether it prints the answers found, by itself (`:main`) or as a module (`:module`)."
confirm(s::Small, k) = confirm(s, k, false) ? :main : confirm(s, k, true) ? :module : :no
function confirm(s::Small, k, inmodule)
    for j in eachindex(s.ans)
        a = alone(CMD, joinpath(OUT, "confirm-$SEED-$k-$j$(inmodule ? "m" : "").jl"), program(s.case, j; inmodule), s.ans[j] === :hang ? 20 : 60)
        (a isa Symbol ? a : replace.(a, "Main.C." => "")) == s.ans[j] || return false
    end
    true
end
include("expected.jl"); include("compare.jl")
rule(s::Small) = s.plain ? classify(s.case, s.ans, PLAINS) : classify(s.case, s.ans)
"The worlds in order, each world's violations made small at once, until the first of rule `UNTIL`: how soon a fault is found."
function until!(ws)
    best = Ref{Any}((typemax(Int), nothing)); others = Dict{String,Int}()
    phase(ws) do w
        while NEXT[] < min(best[][1] - 1, WORLDS) && left() > 0
            i = (NEXT[] += 1); world!(w, i); hs = Dict{String,Hit}(); for (l, v) in HITS, h in v; h.world == i && (!haskey(hs, l) || size_(h.case) < size_(hs[l].case)) && (hs[l] = h); end
            for (l, h) in sort!(collect(hs); by = first); i < best[][1] && left() > 0 || break; s = small!(w, h; stop = () -> left() < 0); s isa Small || continue; r = rule(s); others[r] = min(i, get(others, r, typemax(Int))); r == UNTIL && (best[] = (i, s)); end
        end
    end
    foreach(w -> foreach(stop!, w), ws); i, s = best[]
    s === nothing && (println("finding $UNTIL: not found in $(NEXT[]) worlds of seed $SEED, $(round(Int, time() - T0)) s"); exit(1))
    println("finding $UNTIL: seed $SEED, first at world $i, after $(sum(get(ASKEDAT, k, 0) for k in 1:i)) questions, $(round(Int, time() - T0)) s; $(s.steps) steps to the smallest program; in a fresh process: $(confirm(s, 1))\n  (found before or beside it, rule => world: ", join(("$(k == "" ? "no rule" : k) => $v" for (k, v) in sort!(collect(others); by = last)), ", "), ")")
    for j in eachindex(s.ans); j > 1 && println("# and in a fresh session:"); print(program(s.case, j; ans = s.ans)); end; exit(0)
end
function phase(f, ws); ts = [@async(try f(w) catch e; push!(NOTES, "task $(w[1].id): " * first(sprint(showerror, e, catch_backtrace()), 1500)) end) for w in ws]; foreach(wait, ts); end
function main()
    only = ONE == "" ? 0 : parse(Int, ONE); tgen = TIME * 0.5; ws = [(Worker(2k - 1), Worker(2k), Worker(-k)) for k in 1:JOBS]; UNTIL == "" || until!(ws); AGAINST == "" || compare!(ws)
    phase(ws) do w; while time() - T0 < tgen && NEXT[] < WORLDS && (only == 0 || NEXT[] == 0); i = only == 0 ? (NEXT[] += 1) : (NEXT[] = 1; only); world!(w, i); end; end
    t1 = time() - T0; queue = plan(); nq = length(queue)
    phase(w -> while !isempty(queue) && left() > TIME * 0.12; small!(w, popfirst!(queue); stop = () -> left() < TIME * 0.1); end, ws)
    t2 = time() - T0; foreach(w -> foreach(stop!, w), ws); groups = sort!(collect(SMALL); by = first); ok = Dict{String,Symbol}(); todo = collect(enumerate(groups))
    rules = copy(TRAITS ? RULES : Rule[]); phase(w -> while !isempty(rules); r = popfirst!(rules); STANDS[r.id] = standing(r); end, ws)
    phase(w -> while !isempty(todo); (k, (key, v)) = popfirst!(todo); s = v[1]; ok[key] = confirm(s, k)
        ok[key] != :no && !s.plain && (c = classify(s.case, s.ans); c == "" || !STANDS[c]) && alsoplain(s, k) && (v[1] = Small(s.case, s.ans, s.world, true, s.steps)); end, ws)
    report(groups, ok, t1, t2, nq - length(queue), nq)
end
function report(groups, ok, t1, t2, nsmall, nq)
    println("seed $SEED, $(TRAITS ? "traits" : "plain types")$(flag("all") ? ", --compile-by-facts=all" : ""): $(DONE[]) worlds ($(UNMADE[]) refused), $(ASKED[]) questions in $(round(Int, t1)) s; $nsmall of $nq violations made small in $(round(Int, t2 - t1)) s; $(round(Int, time() - T0)) s in all")
    println(rpad("law", 14), lpad("worlds", 8), lpad("times", 9), lpad("first", 7), lpad("looked at", 11), lpad("plain's", 8), lpad("ours", 6), lpad("neither", 8), "  what it says")
    for l in sort!(unique(vcat(collect(keys(STATIC)), collect(keys(TIMED)), collect(keys(HITS))))); n = length(get(IN, l, ())); println(rpad(l, 14), lpad(n, 8), lpad(get(RAW, l, length(get(HITS, l, ()))), 9), lpad(get(FIRST, l, "-"), 7), (k = get(LOOKED, l, [0, 0, 0]); string(lpad(sum(k), 11), lpad(k[1], 8), lpad(k[2], 6), lpad(k[3], 8))), "  ", says(l)); end
    println("seconds: ", join(("$(k) $(round(v[1]; digits = 1)) for $(round(Int, v[2]))" for (k, v) in sort!(collect(SPENT); by = first)), ", "))
    GONE = Dict{String,Int}(); new = 0; byid = Dict{String,Vector{Any}}()
    for (key, v) in groups; id = v[1].plain ? "plain " * classify(v[1].case, v[1].ans, PLAINS) : classify(v[1].case, v[1].ans); ok[key] == :no && (id = "session"); get(STANDS, id, true) || (GONE[id] = get(GONE, id, 0) + 1; id = ""); push!(get!(byid, id, []), (key, v)); end
    for (id, gs) in sort!(collect(byid); by = first)
        println("\n", "="^100, "\n", id == "" ? "NEW" : id == "session" ? "the answer depends on what the session did before: not broken by the program alone" : startswith(id, "plain") ? "plain Julia's (v1.13.2 breaks it too), $(id[7:end] == "" ? "no rule named" : id[7:end] * ": " * PLAINS[findfirst(r -> r.id == id[7:end], PLAINS)].says)" : "expected, $id: $(RULES[findfirst(r -> r.id == id, RULES)].says)", "   $(length(gs)) smallest programs, from $(sum(g -> length(g[2]), gs)) violations"); id == "" && (new = length(gs))
        sort!(gs; by = g -> size_(g[2][1].case))
        for (key, v) in (id in ("", "plain ", "session") ? gs : first(gs, 3)); s = v[1]; println("-- ", s.case.law, " (", says(s.case.law), ")  seed $SEED worlds ", join(unique(x.world for x in v), " ")); for j in eachindex(s.ans); j > 1 && println("# and in a fresh session:"); print(program(s.case, j; ans = s.ans, inmodule = ok[key] == :module)); end; end
    end
    # for merge.jl: the counts, and each smallest program with its rule and the worlds it came from
    RECORD == "" || serialize(RECORD, (; SEED, worlds = DONE[], refused = UNMADE[], asked = ASKED[], seconds = time() - T0, laws = Dict(l => (length(get(IN, l, ())), get(RAW, l, length(get(HITS, l, ()))), get(FIRST, l, 0), get(LOOKED, l, [0, 0, 0]), says(l)) for l in union(keys(STATIC), keys(TIMED), keys(HITS))), stands = copy(STANDS), 
        groups = [(; id, case = v[1].case, ans = v[1].ans, plain = v[1].plain, law = v[1].case.law, size = size_(v[1].case), worlds = [x.world for x in v], text = join((program(v[1].case, j; ans = v[1].ans, inmodule = ok[key] == :module) for j in eachindex(v[1].ans)), "# and in a fresh session:\n")) for (id, gs) in byid for (key, v) in gs]))
    isempty(NOTES) || (println("\nnotes: $(length(NOTES))"); foreach(n -> println("  ", first(n, 1600)), first(unique(NOTES), 12)))
    for r in RULES; TRAITS && println("finding $(r.id): ", STANDS[r.id] ? "stands" : "gone: its witness in expected.jl answers otherwise" * (haskey(GONE, r.id) ? "; $(GONE[r.id]) programs of its shape are listed as new" : "")); end
    println(new == 0 ? "no new violation" : "$new NEW smallest programs"); exit(new == 0 ? 0 : 1)
end
haskey(ENV, "LAWS_LOAD_ONLY") || main()      # (a probe loads the functions alone)
