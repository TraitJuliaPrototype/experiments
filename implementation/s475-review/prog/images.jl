# images.jl <packages in the order of loading, by commas> [source]: the answers of direct calls, of the image's callers, compiled and
# run-time, and of fresh ones, after every load; `source` includes the packages' files instead (no image)
using TraitWorld
const src = length(ARGS) > 1
am(f, a...) = try Base.invokelatest(f, a...) catch e; e isa MethodError ? (occursin("ambiguous", sprint(showerror, e)) ? :A : :M) : nameof(typeof(e)) end
C = Ref{Any}()
function show_()
    F = Base.invokelatest(getglobal, Main, :SF); M = Base.invokelatest(getglobal, Main, :SM); g(m, s) = Base.invokelatest(getglobal, m, s); n(t) = Base.invokelatest(g(M, t))
    PHA = Base.invokelatest(g(M, :PH){Any}); V(t) = Base.invokelatest(Vector{g(M, t)}, undef, 0)
    out = String[]
    for (i, x) in ((1, (n(:BV),)), (1, (n(:SD),)), (2, (PHA,)), (3, (n(:EM),)), (3, (n(:GW),)), (4, (V(:BV),)), (5, (n(:EM),)), (5, (n(:GW),)), (6, (n(:BV), n(:SD))))
        f = g(F, Symbol(:f, i)); h = eval(:((v...) -> $f(v...)))
        r = (am(f, x...), am(g(F, Symbol(:u, i)), x...), am(g(F, Symbol(:d, i)), Any[x...]), am(h, x...))
        push!(out, allequal(r) ? string(r[1]) : string("DIFFER", r))
    end
    join(out, " ")
end
seen = String[]
for p in split(ARGS[1], ",")
    if src
        s = read(joinpath(@__DIR__, "..", "pkgs", p, "src", "$p.jl"), String)
        s = replace(replace(s, r"\b(using TraitWorld|import) ?,? ?S[MF][^\n]*" => l -> replace(l, r"\bS([MF])\b" => s"..S\1")), "SM.TraitWorld." => "")
        include_string(Main, s, p); 
    else
        Core.eval(Main, :(using $(Symbol(p))))
    end
    push!(seen, p); "SF" in seen && println(rpad(join(seen, ","), 18), Base.invokelatest(show_)); flush(stdout)
end
