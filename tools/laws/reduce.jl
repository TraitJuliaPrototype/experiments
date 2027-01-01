# Making a violation small: every edit that leaves out or simplifies one thing is tried, the smallest first, and taken where the law is still broken.
const RANK = Dict("Int" => 1.0, "S" => 1.0, "X" => 1.1, "Any" => 1.1, "Nothing" => 1.3, "nothing" => 1.3, "Float64" => 1.2, "Real" => 1.2, "Tuple" => 1.3, "Vector" => 1.4, "Type" => 1.5, "Union" => 1.5, "Vararg" => 2.0, "where" => 1.5, "All" => 1.6, "D" => 1.05, "E" => 1.07, "Y" => 1.15, "Z" => 1.2, "W" => 1.0, "V" => 1.05, "G" => 1.07, "A" => 1.1, "B" => 1.15, "T" => 1.0, "Q" => 1.05, "struct" => 1.0, "end" => 0.0, "abstract" => 1.0, "type" => 0.2, "trait" => 1.6, "implement" => 0.5, "delete_membership" => 0.5)
"The size of a case: the words of its programs, each by its rank, and its lines."
function size_(c::Case)
    c.law == "L4.ref" && (c = Case("L3.back", c.world, c.hist, c.args, c.q, c.form, c.at))
    s = script(c)[1]; n = 4.0 * length(s)
    for (k, x) in s; k === :ask && haskey(STATIC, c.law) && continue; for m in eachmatch(r"[A-Za-z_]\w*|\d+|<:|>:", string(x)); n += get(RANK, m.match, 1.25); end; end
    haskey(STATIC, c.law) && foreach(a -> foreach(m -> n += get(RANK, m.match, 1.25), eachmatch(r"[A-Za-z_]\w*|\d+|<:|>:", string(a))), c.args)
    n + (c.form === :ref ? 1 : c.form === :arg ? 0.5 : 0)
end
"Simpler expressions in place of `t`."
function simpler(w, t)
    out = Any[]
    for p in paths(t)
        s = at(t, p); sc = scope(t, p); add(y) = y == s || push!(out, put(t, p, y))
        if s isa Symbol || s isa Int; s in VARS || foreach(add, Any[:Int, :S, :D, :X, :Y, :Any]); s in VARS && !isempty(sc) && foreach(add, Any[:Int, :S]); s isa Int && add(1); continue; end
        if s.head === :call || s.head === :tuple; foreach(add, Any[1, :(S()), :(D())]); s.head === :tuple && (foreach(add, s.args); for i in eachindex(s.args); length(s.args) > 1 && add(Expr(:tuple, s.args[1:i-1]..., s.args[i+1:end]...)); end); continue; end
        foreach(add, Any[:Int, :S, :D, :X, :Y, :Any])
        if s.head === :where
            bs = s.args[2:end]
            for (i, b) in enumerate(bs)
                q = topar(b); rest = Any[bs[1:i-1]; bs[i+1:end]]; W(x, r) = isempty(r) ? x : Expr(:where, x, r...)
                for y in (q.ub, q.lb, :Int, :S); y === nothing || uses(y, q.name) || add(W(subst(s.args[1], Dict{Symbol,Any}(q.name => y)), rest)); end
                q.ub === nothing || add(W(s.args[1], Any[bs[1:i-1]; parx(Par(q.name, q.lb, nothing)); bs[i+1:end]])); q.lb === nothing || add(W(s.args[1], Any[bs[1:i-1]; parx(Par(q.name, nothing, q.ub)); bs[i+1:end]]))
            end
            continue
        end
        as = Any[a isa Expr && a.head in (:<:, :>:) && length(a.args) == 1 ? a.args[1] : a for a in s.args[2:end]]
        foreach(a -> a isa Int || (a isa Expr && a.head === :curly && a.args[1] === :Vararg) || add(a), as)
        for i in 2:length(s.args)
            s.args[1] in (:Union, :Tuple, :All) && add(length(s.args) == 3 && s.args[1] === :All ? s.args[5-i] : curly((s.args[j] for j in eachindex(s.args) if j != i)...))
            s.args[i] == as[i-1] || add(curly(s.args[1:i-1]..., as[i-1], s.args[i+1:end]...))
            as[i-1] isa Expr && as[i-1].head === :curly && as[i-1].args[1] === :Vararg && add(curly(s.args[1:i-1]..., as[i-1].args[2], s.args[i+1:end]...))
        end
        s.args[1] in (:Union, :Tuple, :All, :Type, :Vararg) || length(s.args) > 2 && add(curly(s.args[1:end-1]...)); find(w, s.args[1]) === nothing || add(s.args[1])
    end
    out
end
mapall(f, c::Case) = Case(c.law, World([Dec(d.kind, d.name, [Par(p.name, f(p.lb), f(p.ub)) for p in d.pars], f(d.super), d.impl) for d in c.world.decs], [Mem(f(m.trait), f(m.member), [Par(p.name, f(p.lb), f(p.ub)) for p in m.pars]) for m in c.world.mems]), c.hist, Any[f(a) for a in c.args], c.q, c.form, c.at)
"The parameter `k` of `n` left out of every application."
droparg(x, n, k) = x isa Expr ? (y = Expr(x.head, (droparg(a, n, k) for a in x.args)...); y.head === :curly && y.args[1] === n && length(y.args) > k ? (length(y.args) == 2 ? n : Expr(:curly, (y.args[i] for i in eachindex(y.args) if i != k + 1)...)) : y) : x
with(c::Case; world = c.world, hist = c.hist, args = c.args, form = c.form, at = c.at) = Case(c.law, world, hist, args, c.q, form, at)
function edits(c::Case)
    out = Case[]; w = c.world
    # the history: one event less, or a declaration with its removal
    function h(ks)
        n = Tuple{Symbol,Int}[c.hist[i] for i in eachindex(c.hist) if !(i in ks)]; f = inforce(n)
        f === nothing || c.law == "L3.back" && !isempty(f) || c.law == "L3.grow" && (isempty(n) || n[end][1] !== :add) || push!(out, with(c; hist = n, at = c.at - count(<=(c.at), ks)))
    end
    for i in eachindex(c.hist); h((i,)); for j in i+1:length(c.hist); c.hist[i][2] == c.hist[j][2] && h((i, j)); end; end
    c.form in (:ref, :arg, :kept) && push!(out, with(c; form = c.form === :kept ? :none : :lit)); c.law == "L4.old" && c.at > 0 && push!(out, with(c; at = c.at - 1))
    # the declarations in use
    used = Set(d.name for d in decs(c)); dec!(i, d) = push!(out, with(c; world = World([w.decs[1:i-1]; d; w.decs[i+1:end]], w.mems)))
    for (i, d) in enumerate(w.decs); d.name in used || continue
        d.super === nothing || dec!(i, Dec(d.kind, d.name, d.pars, nothing, false)); d.impl && dec!(i, Dec(d.kind, d.name, d.pars, d.super, false))
        if d.super !== nothing; s = find(w, bare(d.super)); s === nothing || s.super === nothing || !isempty(s.pars) || dec!(i, Dec(d.kind, d.name, d.pars, s.super, d.impl)); for y in simpler(w, d.super); y isa Symbol && find(w, y) === nothing && continue; dec!(i, Dec(d.kind, d.name, d.pars, y, d.impl)); end; end
        d.kind === :trait && dec!(i, Dec(:abstract, d.name, d.pars, d.super, false)); d.kind === :struct || any(e -> bare(e.super) === d.name, w.decs) || any(m -> bare(m.trait) === d.name, w.mems) || dec!(i, Dec(:struct, d.name, d.pars, d.super, false))
        for (k, p) in enumerate(d.pars)
            P(q) = dec!(i, Dec(d.kind, d.name, [d.pars[1:k-1]; q; d.pars[k+1:end]], d.super, d.impl))
            p.ub === nothing || (P(Par(p.name)); foreach(y -> P(Par(p.name, nothing, y)), simpler(w, p.ub)))
            x = mapall(y -> droparg(y, d.name, k), c); s = Dict{Symbol,Any}(p.name => p.ub === nothing ? :Int : p.ub)
            ds = copy(x.world.decs); e = ds[i]; ds[i] = Dec(e.kind, e.name, [Par(q.name, q.lb, subst(q.ub, s)) for (j, q) in enumerate(e.pars) if j != k], subst(e.super, s), e.impl)
            ms = [Mem(m.trait, m.member, filter(q -> uses(m.member, q.name), m.pars)) for m in x.world.mems]; push!(out, with(x; world = World(ds, ms)))
        end
    end
    for i in unique(last.(c.hist)); m = w.mems[i]; mem!(n) = push!(out, with(c; world = World(w.decs, [w.mems[1:i-1]; n; w.mems[i+1:end]])))
        for y in simpler(w, m.member); y === :Any || mem!(Mem(m.trait, y, filter(q -> uses(y, q.name), m.pars))); end; for y in simpler(w, m.trait); find(w, bare(y)) === nothing || mem!(Mem(y, m.member, m.pars)); end
        for (k, p) in enumerate(m.pars); p.ub === nothing || (mem!(Mem(m.trait, m.member, [m.pars[1:k-1]; Par(p.name); m.pars[k+1:end]])); foreach(y -> mem!(Mem(m.trait, m.member, [m.pars[1:k-1]; Par(p.name, nothing, y); m.pars[k+1:end]])), simpler(w, p.ub))); end
    end
    # the types and values; where the second is made from the first, it is made again
    if c.law in ("L2.same", "L5.under", "L5.under0")
        for y in vcat(Any[c.args[1]], simpler(w, c.args[1])), z in (c.law == "L2.same" ? respellings(w, y) : partials(w, y)); push!(out, with(c; args = Any[y, z])); end
        c.law == "L2.same" || (out = [with(x; args = Any[x.args[1], z]) for x in out for z in partials(x.world, x.args[1])])
    else
        for i in eachindex(c.args), y in simpler(w, c.args[i]); push!(out, with(c; args = Any[c.args[1:i-1]; y; c.args[i+1:end]])); end
        for i in eachindex(c.args), y in c.args; y == c.args[i] || (y isa Expr && y.head in (:call, :tuple)) || (c.args[i] isa Expr && c.args[i].head in (:call, :tuple)) || push!(out, with(c; args = Any[c.args[1:i-1]; y; c.args[i+1:end]])); end
    end
    n = size_(c); z = [(size_(x), x) for x in out]; filter!(x -> x[1] < n - 1e-6, z); sort!(z; by = first); seen = Set{String}()
    [x for (_, x) in z if (k = key(x); !(k in seen) && (push!(seen, k); true))]
end
key(c::Case) = join((program(c, k) for k in eachindex(script(c))), "--\n") * (c.form === :kept ? "kept" : "")
"Shrinks `c` with `ask`, which says whether the law is broken at a case."
function shrink(c::Case, ask; stop = () -> false)
    tried = Set{String}(); n = 0
    while !stop()
        done = true
        for x in edits(c); k = key(x); k in tried && continue; push!(tried, k); n += 1; if ask(x); c = x; done = false; break; end; stop() && break; end
        done && break
    end
    c, n
end
bound_in(x) = x isa Expr ? unique(vcat(x.head === :where ? Symbol[parname(b) for b in x.args[2:end]] : Symbol[], (bound_in(a) for a in x.args)...)) : Symbol[]
"The names in the order the program uses them, so that one fault has one text."
function rename(c::Case)
    sub = Dict{Symbol,Any}(); pool = Dict(:trait => [:X, :Y, :Z], :abstract => [:A, :B, :A2, :A3, :A4], :struct => [:S, :D, :E, :F], :wrap => [:W, :V, :G, :H])
    for d in decs(c); k = d.kind === :struct && !isempty(d.pars) ? :wrap : d.kind; sub[d.name] = popfirst!(pool[k]); end
    vn(x) = (k = 0; m = Dict{Symbol,Any}(); foreach(v -> m[v] = (:T, :Q, :R, :P1, :P2, :P3, :P4, :P5, :P6, :P7, :P8, :P9)[k += 1], bound_in(x)); subst(x, m))
    vars(d::Dec) = (m = Dict{Symbol,Any}(p.name => v for (p, v) in zip(d.pars, (:T, :Q))); Dec(d.kind, d.name, [Par(m[p.name], subst(p.lb, m), subst(p.ub, m)) for p in d.pars], subst(d.super, m), d.impl))
    x = mapall(y -> subst(y, sub), c); x = with(x; args = c.law == "L2.same" ? x.args : Any[vn(a) for a in x.args], world = World(vars.(x.world.decs), x.world.mems)); with(x; world = World([Dec(d.kind, get(sub, d.name, d.name), d.pars, d.super, d.impl) for d in x.world.decs if haskey(sub, d.name)], x.world.mems))
end
