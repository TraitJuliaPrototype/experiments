# engrev: every template of gen.jl alone, at each bound that it asks for: does the check take it, and is it right (run at every candidate type)?
#     julia table.jl <shard> <of>
const ARGS2 = copy(ARGS); empty!(ARGS); append!(ARGS, ["1", "0"]); include(joinpath(@__DIR__, "gen.jl"))
const SH, OF = parse.(Int, ARGS2)
const LF = Dict(:T => "x", :VT => "v", :I => "i", :F => "0.5", :S => "s", :B => "(i > 1)", :UT => "u", :VI => "w", :DT => "d", :DI => "di", :CT => "c", :PT => "(x, i)", :FT => "f")
fill_(s) = replace(s, r"\{([A-Zifvs]+)\}" => m -> (k = m[2:end-1]; get(LF, Symbol(k), k)))
rows = Any[]
for t in sort(collect(keys(G))), (g, s) in G[t], b in (:none, :Equatable, :Comparable, :IntegerLike, :FloatLike, :Arithmetic, :Tr)
    g(b) || continue
    b === :none || !g(:none) || b === :Tr && t === :T || continue        # (what asks nothing: at no bound, and a few at the trait)
    push!(rows, (t, s, b))
end
for (k, (t, s, b)) in enumerate(rows)
    k % OF == SH || continue
    names = ["x", "y", "v", "i", "s", "u", "d", "di", "c", "f", "w"]; args = [:T, :T, :VT, :I, :S, :UT, :DT, :DI, :CT, :FT, :VI]
    body = fill_(s); used = [occursin(Regex("\\b$n\\b"), body) for n in names]; used[1] = true
    w = b === :none ? "T" : string("T<:", b === :Equatable ? "Base.Equatable" : b)
    any(used[[3]]) || true
    text = string("export Tr, op1, op2, op3, Box1, unbox, tag, ", occursin("rebox", body) ? "rebox, " : "", "g\n", replace(LIBHEAD, "unbox(b::Box1{T})::T where {T} = b.v\n" => ""), (occursin("rebox", body) ? LIBHEAD2 : replace(LIBHEAD2, r"function rebox.*?\nend\n"s => "", "function rebox" => "function rebox")), "function g(", join([n * "::" * JT[a] for (n, a, q) in zip(names, args, used) if q], ", "), ")::", JT[t], " where {$w}\n    return ", body, "\nend\n")
    t0 = time(); r = load(Main, "A$k", "@enforce_fully_typed @trait_module\n" * text); dt = round(time() - t0; digits = 1)
    M = "A$k"; if !isempty(r); load(Main, "Q$k", text); M = "Q$k"; end
    P = Module(Symbol("P$k")); Core.eval(P, :(using TraitWorld)); Base.invokelatest(Core.eval, P, Meta.parse("using Main.$M"))
    Base.invokelatest(include_string, P, "struct P9; a::Int; end\n$M.op1(p::P9)::Int = p.a\n$M.op2(p::P9)::P9 = P9(p.a + 1)\n@implement Tr P9\n")
    calls = Any[]
    for t2 in Any[BASET; (name = "P9", vals = ["P9(1)", "P9(3)"], mem = Set([:none, :Tr]))]
        b in t2.mem || continue
        V, T = t2.vals[1], t2.name
        al = Dict(:T => V, :VT => "$T[$V, $(t2.vals[2])]", :I => "2", :S => "\"s\"", :UT => V, :DT => "Dict{$T,Int}($V => 1)", :DI => "Dict{Int,$T}(2 => $V)", :CT => "Box1{$T}($V, 1)", :FT => "(z -> 1)", :VI => "[1, 2]")
        push!(calls, (; f = "g", T, ret = t, args = [al[a] for (a, q) in zip(args, used) if q]))
    end
    bad, nob, out = Base.invokelatest(runcalls, P, calls; build = isempty(r))
    println(join((t, b, body, isempty(r) ? "pass" : "refused", bad == 0 ? "runs" : bad == length(calls) ? "never" : "raises $bad/$(length(calls))", nob, dt, short(r, 900), short(join(out, " ;; "), 900)), '\t')); flush(stdout)
end
