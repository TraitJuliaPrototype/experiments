# (finding 620) The proposed repair of jl_could_join, emulated: the member side's union is split before the set side's intersection. no.jl runs with it.
include("types.jl")
const CC = Base.Compiler
cj(S, X) = any(s -> ccall(:jl_could_join, Cint, (Any, Any), s, X) != 0, Base.uniontypes(S))
split_(X) = Base.uniontypes(X)
fixed(a, b) = CC.hasintersect(a, b) || any(y -> cj(a, y), split_(b)) || any(x -> cj(b, x), split_(a))
const no_ = fixed
# (rule, foundation) "A `no` of hasintersect holds in every world": random pairs answered "no", then random memberships (some taken back); a value in both is a wrong "no".
# Also the pairs whose absence would be recorded: once a value is in both, the pair's edge must be met (lookup) and jl_membership_final false.
bottom(t) = (m = Base.unwrap_unionall(t).parameters[3]; m === typeof(Union{}) || m == Type{Union{}})
function looked(sig)      # the lookup of the edge, as the loader asks it
    isdefined(CC, :absence_lookup) && return !isempty(CC.absence_lookup(sig, Base.get_world_counter())[1])
    return !isempty(Base._methods_by_ftype(sig, -1, Base.get_world_counter()))
end
function run(seed)
    rng = Xoshiro(seed); M = newmod(); vals = Any[Base.invokelatest(ev, M, v) for v in VALS]; bad = String[]; n = 0; nn = 0; nc = 0; d = Any[]
    for _ in 1:rand(rng, 0:3); s, m = member(rng); declare(M, s, m) && push!(d, (s, m)); end
    pairs = Any[]; cells = Any[]
    for i in 1:260
        a, b = i > 150 ? (rtype(rng, 0), rand(rng, ["Q", "Q", "R", "P{Int}", "S1", "P"])) : (rtype(rng), rtype(rng)); i > 200 && ((a, b) = (b, a)); (occursin(r"\b(Q|R|P|S1|All)\b", a * b)) || continue
        ta, tb = try ev(M, a), ev(M, b) catch; continue end
        n += 1
        Base.invokelatest(no_, ta, tb) || (nn += 1; push!(pairs, (a, b, ta, tb)))
        c = Base.invokelatest() do; CC.typeintersect(ta, tb) === Union{} && CC.negative_fold_blocked(ta, tb) ? ccall(:jl_membership_final_cells, Any, (Any, Any), ta, tb) : nothing; end
        c isa Core.SimpleVector && (nc += 1; push!(cells, (a, b, ta, tb, c)))
    end
    for step in 1:4
        for _ in 1:rand(rng, 1:3); s, m = member(rng); declare(M, s, m) && push!(d, (s, m)); end
        if rand(rng) < 0.3 && !isempty(d)
            i = rand(rng, eachindex(d)); s, m = d[i]
            (try ev(M, "delete_membership($s, $m)"); true catch; false end) && deleteat!(d, i)
        end
        Base.invokelatest() do
            for (a, b, ta, tb) in pairs, (v, x) in zip(VALS, vals)
                (x isa ta && x isa tb) && push!(bad, "NO step $step: $v is in $a and $b; $d")
            end
            for (a, b, ta, tb, c) in cells, (v, x) in zip(VALS, vals)
                (x isa ta && x isa tb) || continue
                any(looked, c) || push!(bad, "EDGE step $step: $v is in $a and $b, the edge $(collect(c)) is not met; $d")
            end
        end
    end
    global joined += Base.invokelatest(() -> count(x -> x isa getglobal(M, :Q), vals)); global decls += length(d)
    return n, nn, nc, bad
end
joined = 0; decls = 0
let lo = parse(Int, ARGS[1]), hi = parse(Int, ARGS[2]), t = [0, 0, 0, 0]
    for s in lo:hi
        n, nn, nc, bad = Base.invokelatest(run, s); t .+= (n, nn, nc, !isempty(bad))
        for k in ("NO", "EDGE"); b = filter(startswith(k), bad); isempty(b) || println("seed $s WRONG ", length(b), ": ", first(first(b), 420)); end; flush(stdout)
    end
    println("seeds ", hi - lo + 1, ", pairs ", t[1], ", answered no ", t[2], ", recordable ", t[3], ", wrong seeds ", t[4], ", in Q at the end ", joined, ", declared ", decls)
end
