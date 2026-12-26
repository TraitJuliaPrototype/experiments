# E-1012: the reviewer's random programs (../engrev/gen.jl, the same seeds, so the same package A): each function of a group that passes the check,
# read with its variables at a union of two (`Bounds.union_reading`), and called at unions. A row per function and union:
#     seed, function, bound, the verdict closed over its calls (`Bounds.union_verdict`), union, `right` or `wrong`, `parts right` or `parts wrong` (the same call at each part of the union alone), whose reading refuses it, its own fault, the first error
#     julia gen_union.jl <first seed> <n>
const MINE = parse.(Int, ARGS[1:2]); empty!(ARGS); append!(ARGS, ["1", "0"])
include(joinpath(@__DIR__, "../engrev/gen.jl"))
const BU = TW.Bounds
const UNIONS = Dict(:none => [("Union{Int,String}", ["1", "\"b\""], ["Int", "String"]), ("Union{Missing,Float64}", ["2.5", "missing"], ["Float64", "Missing"])],
    (b => [("Union{Int,Float64}", ["1", "2.5"], ["Int", "Float64"])] for b in (:Equatable, :Comparable, :Arithmetic))...,
    :IntegerLike => [("Union{Int,UInt8}", ["1", "0x03"], ["Int", "UInt8"])], :FloatLike => [("Union{Float64,Float32}", ["1.5", "2.5f0"], ["Float64", "Float32"])])
arg(k, T, a, b) = k === :T ? a : k === :VT ? "$T[$a, $b, $a]" : k === :UT ? a : k === :I ? "2" : k === :S ? "\"s\"" : k === :DT ? "Dict{$T,Int}($a => 1, $b => 2)" : k === :CT ? "Box1{$T}($a, 1)" : k === :FT ? "(z -> 1)" : error(k)
function calls_at(h, T, vs)      # (each value of the union first, once)
    [(; f = h.name, T, ret = h.ret, args = String[arg(k, T, xor(isodd(i), sw) ? vs[1] : vs[end], xor(isodd(i), sw) ? vs[end] : vs[1]) for (i, k) in enumerate(h.args)]) for sw in (false, true)]
end
sayf(v) = isempty(v.faults) ? "" : (f = first(v.faults); string(f.kind, " ", short(string(f.what), 260)))
function group_(seed)
    R[] = Xoshiro(seed); loose = coin(get(ENV, "FILTER", "") == "1" ? 0.1 : 0.5); hs = Any[]
    for k in 1:rand(R[], 1:3); push!(hs, func("g$k", copy(hs), loose)); end
    return hs
end
# `ALT=1`: the other rule instead (the README's "asked at the caller's types"): what a build says of each call at its own types (`Bounds.ask_build`,
# what a checked caller of known types is told): seed, function, bound, `asked`, union, `right` or `wrong`, parts, then `builds`, `fails`, or `lacks-<how>`
# where it builds and calls what no method takes (`checked`, `ends`: certain; `maybe`: on a branch that may not run), and the first such call
const QUICK = get(ENV, "QUICK", "") == "1"; const SKIP = split(get(ENV, "SKIP", ""), ',')
const ALT = get(ENV, "ALT", "") == "1"
function asked(P, h, calls)
    worst = "builds"; why = ""; rank(x) = findfirst(==(x), ["builds", "lacks-maybe", "lacks-ends", "lacks-checked", "fails"])
    for c in calls
        ts = Any[Base.invokelatest(typeof, Core.eval(P, Meta.parse(a))) for a in c.args]
        sig = Tuple{typeof(Base.invokelatest(getglobal, P, Symbol(h.name))), ts...}
        A = BU.Asking(Base.get_world_counter(), TW._build_base()); a = try BU.ask_build(A, sig) finally BU.end_asking!(A) end
        for (w, y) in (a.state === :fails ? [("fails", a.why)] : [("lacks-$(x[2])", string(BU.CallText(x[1]))) for x in a.none])
            rank(w) > rank(worst) && ((worst, why) = (w, string(y)))
        end
    end
    return worst, short(why, 260)
end
function mine(seed)
    A, _, _ = group(seed); hs = group_(seed)
    @assert all(h -> occursin(h.text, A), hs)
    ra = load(Main, "A$seed", "@enforce_fully_typed @trait_module\n" * A)
    isempty(ra) || return println(seed, "\tA refused")
    M = Base.invokelatest(getglobal, Main, Symbol("A$seed")); P = Module(Symbol("Prog$seed")); Core.eval(P, :(using TraitWorld)); Base.invokelatest(Core.eval, P, Meta.parse("using Main.A$seed"))
    es = BU.bounds_entries(M)
    for h in hs
        haskey(UNIONS, h.bound) || (println(join((seed, h.name, h.bound, "bounded by the group's trait"), '\t')); continue)
        m = only(m for m in es if m.name === Symbol(h.name) && !BU.is_forwarder(m))        # (the method as written, not what boxes a function given to it)
        if ALT
            isempty(BU.inside_types(BU.check_signatures_of(m)[1].sig)) && continue
            for (T, vs, ps) in UNIONS[h.bound]
                cs = calls_at(h, T, vs); bad, _, _ = runcalls(P, cs; build = false); pb = sum(runcalls(P, calls_at(h, p, [x, x]); build = false)[1] for (p, x) in zip(ps, vs))
                w, y = Base.invokelatest(asked, P, h, cs)
                println(join((seed, h.name, h.bound, "asked", T, bad == 0 ? "right" : "wrong", pb == 0 ? "parts right" : "parts wrong", w, y), '\t'))
            end
            continue
        end
        if QUICK       # (a group whose whole reading does not end: each function read to its first fault, `first fault`; one without any closed over its calls)
            println("BEGIN\t", seed, "\t", h.name); flush(stdout); h.name in SKIP && continue
            us = Any[BU.at_unions(cs) for cs in BU.check_signatures_of(m)]; us[1] === nothing && continue
            v = BU.reading_at(us[1]; first_only = true); c = isempty(v.faults) ? BU.union_verdict(m) : (Symbol("first fault"), nothing, m)
            for (T, vs, ps) in UNIONS[h.bound]
                bad, _, out = runcalls(P, calls_at(h, T, vs); build = false); pb = sum(runcalls(P, calls_at(h, p, [x, x]); build = false)[1] for (p, x) in zip(ps, vs))
                println(join((seed, h.name, h.bound, c[1], T, bad == 0 ? "right" : "wrong", pb == 0 ? "parts right" : "parts wrong", c[3] === m ? "itself" : string("by ", c[3].name), sayf(v), short(join(out, " ;; "), 300)), '\t'))
            end
            flush(stdout); continue
        end
        rows = BU.union_reading(m); isempty(rows) && (println(join((seed, h.name, h.bound, "no variable inside a type"), '\t')); continue)
        v = rows[1][2]; c = BU.union_verdict(m); rests = c[1] === :pass ? "pass" : c[3] === m ? "itself" : string("by ", c[3].name)
        for (T, vs, ps) in UNIONS[h.bound]
            bad, _, out = runcalls(P, calls_at(h, T, vs); build = false)
            pb = sum(runcalls(P, calls_at(h, p, [x, x]); build = false)[1] for (p, x) in zip(ps, vs))
            println(join((seed, h.name, h.bound, c[1], T, bad == 0 ? "right" : "wrong", pb == 0 ? "parts right" : "parts wrong", rests, sayf(v), short(join(out, " ;; "), 300)), '\t'))
        end
    end
end
for s in MINE[1]:MINE[1]+MINE[2]-1
    println("BEGIN\t", s); flush(stdout)
    try Base.invokelatest(mine, s) catch e; println(s, "\tHARNESS\t", short(sprint(showerror, unwrap_(e)), 500)) end
    flush(stdout)
end
