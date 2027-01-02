# Two builds asked the same questions: where the second (`--against`) answers otherwise. compare.sh starts it. See README.md.
const ASKS = [:sub, :decl, :isa, :meets, :above, :joined]
const SAYS2 = Dict(:sub => "A <: B", :decl => "A under B, declared", :isa => "v isa A", :meets => "A and B meet", :above => "typejoin is above both", :joined => "typejoin is not Any")
const DIFF = Dict{Tuple{Symbol,Bool},Vector{Int}}(); const DIFFS = Dict{Any,Vector{Hit}}(); const LOST = [0, 0, 0]      # asked, yes to no, no to yes, raises in one; worlds that one build alone did not answer
function bits!(ws, i, r, w)
    ts, _, _, vs = pool(r, w); J(v) = join(v, '\x1e'); q = join(["bits", J(l for d in w.decs for l in text(d)), J(text.(w.mems)), J(deltext.(w.mems)), J(ts), J(vs)], '\x1d')
    a, b = fetch.([@async(request(ws[k], q, 30.0)) for k in 1:2]); for (k, x) in ((1, a), (2, b)); x isa Symbol && (LOST[k] += 1; push!(NOTES, "world $i: build $k: $x")); end
    (a isa Symbol || b isa Symbol) && return; x, y = split(a, '\x1d'), split(b, '\x1d'); (length(x) == 1 || length(y) == 1) && return
    (x[1] == y[1] && length(x) == length(y)) || (LOST[3] += 1; return push!(NOTES, "world $i: the two builds accept other memberships or removals: $(x[1]) and $(y[1])"))
    acc = parse.(Int, split(x[1], ','; keepempty = false)); add = [(:add, k) for k in acc]; h = vcat(add, [(:del, k) for k in reverse(acc)]); nv = length(vs); arg(k) = k <= nv ? vs[k] : ts[k-nv]
    for k in 2:length(x); off = k > 7; q = ASKS[(k - 2) % 6 + 1]; n = get!(DIFF, (q, off), [0, 0, 0, 0]); n[1] += length(x[k]); x[k] == y[k] && continue; m = q === :isa ? nv : length(ts)
        for (j, (c, d)) in enumerate(zip(x[k], y[k])); c == d && continue; e = c == '1' && d == '0' ? 2 : c == '0' && d == '1' ? 3 : 4; n[e] += 1; t, s = divrem(j - 1, m)
            v = get!(DIFFS, (e, q, off), Hit[]); length(v) < 2000 && push!(v, Hit(i, Case("compare", w, off ? h : add, Any[q === :isa ? vs[s+1] : ts[s+1], ts[t+1]], q, off ? :kept : :none, 0))); end
    end
end
"The answers of the two builds to a case, as a pair; `nothing` where one cannot make it."
both(ws, c, limit = 4.0) = (s = script(c)[1]; a = fetch.([@async(runsteps(ws[k], s, limit)) for k in 1:2]); any(x -> x isa Vector && any(startswith("ERROR"), x), a) ? nothing : Tuple(x isa Symbol ? string(x) : x[1] for x in a))
function compare!(ws)
    tgen = TIME * 0.5; phase(ws) do w; while time() - T0 < tgen && NEXT[] < WORLDS; i = (NEXT[] += 1); r = Xoshiro(hash((SEED, i))); d = genworld(r, TRAITS); DONE[] += 1; bits!(w, i, r, d); end; end
    t1 = time() - T0; small = Dict{String,Any}(); queue = Any[]; ks = sort!(collect(keys(DIFFS)); by = string)
    for k in ks; z = sort!([(size_(h.case), h.world, h) for h in DIFFS[k]]; by = x -> (x[1], x[2])); seen = Set{Int}(); DIFFS[k] = [h for (_, i, h) in z if !(i in seen) && (push!(seen, i); true)]; end
    for n in 1:KEEP, k in ks; n <= length(DIFFS[k]) && push!(queue, (k, DIFFS[k][n])); end
    phase(ws) do w; while !isempty(queue) && left() > TIME * 0.08; k, h = popfirst!(queue); a = both(w, h.case, 10.0); (a === nothing || a[1] == a[2]) && (push!(NOTES, "world $(h.world): the builds agree when asked alone: " * replace(key(h.case), '\n' => "; ")); continue)
        c, _ = shrink(h.case, x -> both(w, x) == a; stop = () -> left() < TIME * 0.05); d = rename(c); both(w, d) == a && (c = d); push!(get!(small, string(k[1]) * key(c), Any[k, c, a, Int[]])[4], h.world); end; end
    foreach(w -> foreach(stop!, w), ws)
    println("seed $SEED: $(DONE[]) worlds on two builds in $(round(Int, t1)) s, $(round(Int, time() - T0)) s in all; not answered by the first build $(LOST[1]), by the second $(LOST[2]), other memberships accepted $(LOST[3])")
    println(rpad("question", 26), rpad("memberships", 13), lpad("asked", 12), lpad("yes to no", 11), lpad("no to yes", 11), lpad("one raises", 12))
    for q in ASKS, off in (false, true); n = get(DIFF, (q, off), nothing); n === nothing || println(rpad(SAYS2[q], 26), rpad(off ? "taken back" : "in force", 13), lpad(n[1], 12), lpad(n[2], 11), lpad(n[3], 11), lpad(n[4], 12)); end
    for e in (2, 4, 3); v = sort!([x for x in values(small) if x[1][1] == e]; by = x -> (size_(x[2]), key(x[2]))); isempty(v) && continue
        println("\n", "="^100, "\n", ("", "YES on the first build, NO on the second", "no on the first build, yes on the second", "one of the two raises, or does not end")[e], "   $(length(v)) smallest programs")
        for (_, c, a, is) in first(v, parse(Int, opt("show", "12"))); println("-- worlds ", join(sort(is), " ")); print(replace(program(c; ans = [[a[1]]]), "# $(a[1])\n" => "# first: $(a[1]), second: $(a[2])\n")); end; end
    isempty(NOTES) || (println("\nnotes: $(length(NOTES))"); foreach(n -> println("  ", first(n, 700)), first(unique(NOTES), 12)))
    exit(0)
end
