# question 5: what the option `unions = true` says of `f` in a small package, and what calls at real unions of two and three types give.
#   A=open tools-local/onnode.sh -c 4 -- bash one.sh uni.jl uni.txt
# A file holds programs: `## <name>`, the methods, `#> <a call>`.
const SRC = read(joinpath(@__DIR__, "cases.jl"), String)
include_string(Main, first(split(SRC, "\nfunction main(")), "cases.jl")
const B = TraitWorld.Bounds
const U2 = "Union{Int,String}"; const U3 = "Union{Int,String,Float64}"
function main(file)
    n = [0, 0, 0, 0]
    for (i, t) in enumerate(split(read(file, String), r"^## "m)[2:end])
        name, rest = split(t, '\n'; limit = 2)
        ls = split(rest, '\n'); calls = [l[4:end] for l in ls if startswith(l, "#> ")]
        body = join([l for l in ls if !startswith(l, "#> ")], '\n')
        P, why = load("P$i", "@enforce_fully_typed @trait_module", body)
        println("## ", name)
        P === nothing && (println("   refused as shipped: ", first(why, 400)); n[4] += 1; continue)
        vs = Base.invokelatest(B.check_unions, Method[m for m in methods(Base.invokelatest(getglobal, P, :f)) if parentmodule(m) === P])
        takes = !isempty(vs) && all(B.takes_unions, vs)
        for v in vs; println("   option: ", B.takes_unions(v) ? "takes a union" : "needs one type: " * first(replace(B.one_type_line(v), r"\s+" => " "), 300), "   (asked: ", join(first.(v.vars), ","), ")"); end
        isempty(vs) && println("   option: not asked")
        bad = false
        for c in calls
            r = try v = Base.invokelatest(include_string, P, String(c)); "gives " * first(replace(Base.invokelatest(repr, v), "Main.$(nameof(P))." => ""), 120)
                catch e; k = kind(e); k in ("AMBIGUOUS", "METHOD", "TYPE") && (bad = true); "RAISES $k: " * flat(e, 200) end
            println("   ", c, "  ", r)
        end
        println("   = ", takes ? (bad ? "WRONG: TAKES, RAISES" : "takes, runs") : isempty(vs) ? "not asked" : (bad ? "one, rightly" : "ONE, RUNS")); n[takes ? (bad ? 1 : 2) : 3] += 1
    end
    println("takes and raises: $(n[1]); takes and runs: $(n[2]); needs one type or not asked: $(n[3]); refused as shipped: $(n[4])")
end
main(ARGS[1])
