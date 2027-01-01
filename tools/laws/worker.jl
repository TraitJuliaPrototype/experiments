# The build under test, asked by run.jl over a pipe. A request is one line, its fields apart by \x1d and their items by \x1e.
#   run   <steps>                                                  each step `D text` (a declaration), `O text` (one that may fail) `M text` (one that may be refused: says `ok` or `refused`) or `A text` (a question): its answers
#   bulk  <declarations> <memberships> <their removals> <types> <values> <spellings i,j> <partial applications i,j>    the violations, by index
using Random
const HASTRAITS = !isempty(ARGS) && ARGS[1] == "traits"
HASTRAITS && @eval using TraitWorld
Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
# where the worker is, for a question that does not end: four numbers in memory shared with run.jl
const PROG = length(ARGS) > 1 ? open(f -> ccall(:mmap, Ptr{Int32}, (Ptr{Cvoid}, Csize_t, Cint, Cint, Cint, Int64), C_NULL, 16, 3, 1, fd(f), 0), ARGS[2], "r+") : Ptr{Int32}(0)
at(s, i = 0, j = 0) = PROG === Ptr{Int32}(0) ? nothing : (unsafe_store!(PROG, s % Int32, 1); unsafe_store!(PROG, i % Int32, 2); unsafe_store!(PROG, j % Int32, 3); nothing)
const DECLARED = isdefined(Base, :subtype_declared); const C = Base.Compiler; const LAT = C.JLTypeLattice()
decl(a, b) = DECLARED ? Base.subtype_declared(a, b) : a <: b
same(a, b) = DECLARED ? Base.same_type(a, b) : a == b
fresh() = (m = Module(:C); HASTRAITS && Core.eval(m, :(using TraitWorld)); m)
ev(m, s) = Core.eval(m, Meta.parse(s))
name(e) = string("raises ", nameof(typeof(e)))
function answer(m, s)
    v = try ev(m, s) catch e; e isa InterruptException && rethrow(); return name(e isa LoadError ? e.error : e) end
    try sprint(show, v; context = :module => m) catch e; "prints " * name(e) end
end
function run(steps)
    m = fresh(); out = String[]
    for (i, s) in enumerate(steps); k, t = s[1], s[3:end]; at(1000 + i)
        k == 'A' && (push!(out, answer(m, t)); continue)
        try ev(m, t); k == 'M' && push!(out, "ok") catch e; k == 'O' && continue; k == 'M' && (push!(out, "refused"); continue); return ["ERROR " * first(replace(sprint(showerror, e), '\n' => ' '), 300)] end
    end
    out
end
const INTERSECT = Ref{Any}(typeintersect)      # (the compiler takes typeintersect for a question that cannot raise, and leaves out the catch around it)
const LIMIT = 40
mutable struct Found; v::Vector{String}; n::Dict{String,Int}; asked::Int; end
function bad(f, law, ix...)
    n = f.n[law] = get(f.n, law, 0) + 1
    n <= LIMIT ? push!(f.v, string(law, " ", join(ix, " "))) : (k = rand(1:n); k <= LIMIT && push!(f.v, string(law, " ", join(ix, " "))))
end
types(m, ts) = Any[try (t = ev(m, s); t isa Type && !(t isa Core.TypeofBottom) ? t : nothing) catch; nothing end for s in ts]
function matrices(T, V, s0)
    n = length(T); sub = falses(n, n); dec = falses(n, n); sam = falses(n, n); isa_ = falses(length(V), n); J = Matrix{Any}(nothing, n, n)
    for j in 1:n, i in 1:n; (T[i] === nothing || T[j] === nothing) && continue
        at(s0 + 1, i, j); sub[i, j] = T[i] <: T[j]; at(s0 + 2, i, j); dec[i, j] = decl(T[i], T[j]); at(s0 + 3, i, j); sam[i, j] = same(T[i], T[j]); end
    for j in 1:n, k in eachindex(V); (V[k] === nothing || T[j] === nothing) && continue; at(s0 + 4, k, j); isa_[k, j] = V[k][] isa T[j]; end
    for j in 1:n, i in 1:n; (T[i] === nothing || T[j] === nothing) && continue; at(s0 + 5, i, j); J[i, j] = typejoin(T[i], T[j]); end
    (; sub, dec, sam, isa_, J)
end
trans(f, law, M, n) = for j in 1:n, i in 1:n; M[i, j] && i != j || continue; for k in 1:n; M[j, k] && !M[i, k] && bad(f, law, i, j, k); end; end
"The laws that hold in one world, on the types `T` and the values `V` (the types are values too, after the others)."
function static(f, T, V, nv, M, spell, part, s0, all)
    n = length(T); ok = findall(!isnothing, T); (; sub, dec, sam, isa_, J) = M; pre = all ? "" : "kept:"
    for i in ok; sub[i, i] || bad(f, pre * "L1.refl", i); DECLARED && !dec[i, i] && bad(f, pre * "L1.refl0", i); end
    for i in ok; at(s0 + 12, i, i); try Vector{T[i]} catch; bad(f, pre * "answers.vec", i) end; end
    trans(f, pre * "L1.trans", sub, n); DECLARED && trans(f, pre * "L1.trans0", dec, n)
    for i in ok, j in ok
        DECLARED && dec[i, j] && !sub[i, j] && bad(f, pre * "L1.contains", i, j)
        sub[i, j] && for k in eachindex(V); isa_[k, i] && !isa_[k, j] && bad(f, pre * "L1.value", k, i, j); end
        DECLARED && !(decl(T[i], J[i, j]) && decl(T[j], J[i, j])) && bad(f, pre * "L7.join0", i, j)
        T[i] <: J[i, j] && T[j] <: J[i, j] || bad(f, pre * "L7.join", i, j)
        i < j && sam[i, j] && for k in ok
            sub[i, k] == sub[j, k] || bad(f, pre * "L2.under", i, j, k); sub[k, i] == sub[k, j] || bad(f, pre * "L2.above", i, j, k)
            DECLARED && (dec[i, k] == dec[j, k] || bad(f, pre * "L2.under0", i, j, k); dec[k, i] == dec[k, j] || bad(f, pre * "L2.above0", i, j, k))
        end
        i < j && sam[i, j] && for k in eachindex(V); isa_[k, i] == isa_[k, j] || bad(f, pre * "L2.holds", k, i, j); end
    end
    for (i, j) in part; (T[i] === nothing || T[j] === nothing) && continue; sub[i, j] || bad(f, pre * "L5.under", i, j); DECLARED && !dec[i, j] && bad(f, pre * "L5.under0", i, j); end
    f.asked += 4 * length(ok)^2 + length(ok) * count(!isnothing, V)
    all || (for i in ok, j in ok; at(s0 + 6, i, j); try INTERSECT[](T[i], T[j]) catch; bad(f, "kept:answers.inter", i, j) end; end; return)
    for (i, j) in spell; (T[i] === nothing || T[j] === nothing) && continue; sam[i, j] || bad(f, "L2.same", i, j); end
    for k in 1:nv, i in ok; V[k] === nothing && continue; v = V[k][]; v isa Type && continue; (typeof(v) <: T[i]) == isa_[k, i] || bad(f, "L1.typeof", k, i); end
    for i in ok, j in ok
        at(s0 + 6, i, j); I = try INTERSECT[](T[i], T[j]) catch; bad(f, "answers.inter", i, j); continue end; for k in eachindex(V); isa_[k, i] && isa_[k, j] && !(V[k][] isa I) && bad(f, "L1.meet", k, i, j); end
        i < j || continue; a, b = T[i], T[j]
        at(s0 + 7, i, j); r = (a == b, isequal(a, b), a isa Type{b}, b isa Type{a}); r[1] || r[2] || r[3] || r[4] || sam[i, j] || continue
        (allequal(r) && r[1] == (try Vector{a} == Vector{b} catch; r[1] end)) || bad(f, "L6.eq", i, j)
        r[3] && !(hash(a) == hash(b) && haskey(Dict{Any,Int}(b => 1), a)) && bad(f, "L6.hash", i, j)
    end
    one = [(i, j) for i in ok for j in ok if i != j && (sam[i, j] || T[i] == T[j])]
    for (i, j) in (length(one) > 4 ? rand(one, 4) : one)      # a method at `Type{A}`, called with `B`
        at(s0 + 11, i, j); g = gensym(:g); Core.eval(Main, :($g(::$(Type{T[i]})) = 1)); Core.eval(Main, :($g(::Any) = 0))
        (Core.eval(Main, :($g($(QuoteNode(T[j]))))) == 1) == (T[j] isa Type{T[i]}) || bad(f, "L6.method", i, j)
    end
    for (i, j) in ((rand(ok), rand(ok)) for _ in 1:150)
        at(s0 + 8, i, j); p = Base.promote_typejoin(T[i], T[j]); T[i] <: p && T[j] <: p || bad(f, "L7.promote", i, j)
        at(s0 + 9, i, j); p = C.tmerge(LAT, T[i], T[j]); p isa Type && T[i] <: p && T[j] <: p || bad(f, "L7.tmerge", i, j)
    end
    vs = filter(k -> V[k] !== nothing, 1:nv); isempty(vs) || if rand() < 0.5; i, j = rand(vs), rand(vs); a, b = V[i][], V[j][]; at(s0 + 10, i, j); e = eltype(map(identity, Any[a, b])); a isa e && b isa e || bad(f, "L7.map", i, j); end
    f.asked += 5 * length(ok)^2 + 300
end
function bulk(ds, adds, dels, ts, vs, spell, part)
    m = fresh(); f = Found(String[], Dict{String,Int}(), 0); Random.seed!(hash(ts))      # (so that a world asks the same questions in each run)
    for d in ds; try ev(m, d) catch e; return f, "ERROR " * d * ": " * first(replace(sprint(showerror, e), '\n' => ' '), 300) end; end
    val(T, vs) = vcat(Any[try Ref{Any}(ev(m, s)) catch; nothing end for s in vs], Any[t === nothing ? nothing : Ref{Any}(t) for t in T])
    L = Base.invokelatest      # (a membership holds from the next world on: this function runs in the world it was called in)
    T0 = types(m, ts); V0 = val(T0, vs); M0 = L(matrices, T0, V0, 0); n = length(ts); nv = length(vs)
    isempty(adds) && (L(static, f, T0, V0, nv, M0, spell, part, 0, true); return f, "")
    acc = Int[]; for (i, a) in enumerate(adds); try ev(m, a); push!(acc, i) catch; end; end
    T1 = types(m, ts); V1 = val(T1, vs); M1 = L(matrices, T1, V1, 100); L(static, f, T1, V1, nv, M1, spell, part, 100, true)
    for j in 1:n, i in 1:n
        M0.sub[i, j] && !M1.sub[i, j] && bad(f, "L3.grow.sub", i, j)
        M0.J[i, j] !== nothing && M1.J[i, j] !== nothing && !L(same, M0.J[i, j], M1.J[i, j]) && bad(f, "L7.world", i, j)
    end
    for j in 1:n, k in eachindex(V0); M0.isa_[k, j] && !M1.isa_[k, j] && bad(f, "L3.grow.isa", k, j); end
    for i in reverse(acc); try ev(m, dels[i]) catch e; return f, "acc " * join(acc, ",") * " REFUSED " * dels[i] * ": " * first(replace(sprint(showerror, e), '\n' => ' '), 300) end; end
    T2 = types(m, ts); V2 = val(T2, vs); M2 = L(matrices, T2, V2, 200)
    for i in 1:n; (T0[i] === nothing) != (T2[i] === nothing) && bad(f, "L3.back.app", i); end
    for j in 1:n, i in 1:n; (T0[i] === nothing || T0[j] === nothing || T2[i] === nothing || T2[j] === nothing) && continue
        M0.sub[i, j] == M2.sub[i, j] || bad(f, "L3.back.sub", i, j); M0.dec[i, j] == M2.dec[i, j] || bad(f, "L3.back.decl", i, j); L(same, M0.J[i, j], M2.J[i, j]) || bad(f, "L3.back.join", i, j); end
    for j in 1:n, k in 1:nv; (V0[k] === nothing || V2[k] === nothing || T0[j] === nothing || T2[j] === nothing) && continue; M0.isa_[k, j] == M2.isa_[k, j] || bad(f, "L3.back.isa", k, j); end
    # the types made while the memberships held, after they ended
    Mk = L(matrices, T1, V1, 300); L(static, f, T1, V1, nv, Mk, spell, part, 300, false)
    f, "acc " * join(acc, ",")
end
"The plain answers, for a comparison of two builds: a letter for each question, the memberships in force and then taken back."
function bits(ds, adds, dels, ts, vs)
    m = fresh(); for d in ds; try ev(m, d) catch; return "ERROR"; end; end
    acc = Int[]; for (i, a) in enumerate(adds); try ev(m, a); push!(acc, i) catch; end; end
    T = Any[try (t = ev(m, s); t isa Type && !(t isa Core.TypeofBottom) ? t : nothing) catch; nothing end for s in ts]; V = Any[try Ref{Any}(ev(m, s)) catch; nothing end for s in vs]
    function one(f, A, B)
        o = IOBuffer(); for j in eachindex(B), i in eachindex(A); a = A[i]; b = B[j]      # (loops over indices: no code made for each type)
            write(o, a === nothing || b === nothing ? '-' : (x = try f(a, b) catch; nothing end; x === nothing ? 'E' : x ? '1' : '0')); end
        String(take!(o))
    end
    ask() = [one(<:, T, T), one(decl, T, T), one((v, t) -> v[] isa t, V, T), one((a, b) -> INTERSECT[](a, b) !== Union{}, T, T), one((a, b) -> (j = typejoin(a, b); a <: j && b <: j), T, T), one((a, b) -> typejoin(a, b) !== Any, T, T)]
    on = Base.invokelatest(ask); for i in reverse(acc); try ev(m, dels[i]) catch; return join([join(acc, ','); on], '\x1d'); end; end
    join([join(acc, ','); on; Base.invokelatest(ask)], '\x1d')
end
pairs_(s) = [Tuple(parse.(Int, split(p, ','))) for p in split(s, '\x1e'; keepempty = false)]
items(s) = split(s, '\x1e'; keepempty = false)
println("ready ", DECLARED); flush(stdout)
for line in eachline(stdin)
    r = split(line, '\x1d')
    if r[1] == "run"; println(join(Base.invokelatest(run, items(r[2])), '\x1e'))
    elseif r[1] == "bits"; println(Base.invokelatest(bits, items(r[2]), items(r[3]), split(r[4], '\x1e'), items(r[5]), items(r[6])))
    elseif r[1] == "bulk"; f, s = Base.invokelatest(bulk, items(r[2]), items(r[3]), split(r[4], '\x1e'), items(r[5]), items(r[6]), pairs_(r[7]), pairs_(r[8]))
        println(s, '\x1d', join(f.v, '\x1e'), '\x1d', join(("$k=$v" for (k, v) in f.n), '\x1e'), '\x1d', f.asked)
    end
    flush(stdout)
end
