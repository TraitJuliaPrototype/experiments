include("lib.jl")
for (n, calls) in (("heap", ["drain!(heap([3, 1, 2]))", "topk([3.0, 1.0, 2.0], 2)", "string(heap([\"b\", \"a\"]))", "sum(collect(heap([1, 2])))", "drain!(merge_heaps(heap([3]), heap([1])))"]),
                   ("parser", ["evaluate(\"1 + 2*(x - 3)^2\", Dict(\"x\" => 5.0))", "parse_settings(\"a = 1 # c\\nb = x\")", "field(parse_settings(\"a = 1\"), \"a\", 2.5)", "field(parse_settings(\"a = 1\"), \"b\", 7)", "evaluate(\"1 + ?\")"]),
                   ("fixed", ["polyval([Fixed(1.5), Fixed(2.0)], Fixed(3.0))", "total([Fixed(1.5), Fixed(2.0)])", "dot_([1.0, 2.0], [3.0, 4.0])", "midpoint(hull([1.0, 4.0]))", "1.0 in hull([1.0, 4.0])", "mean_([1.0, 2.0])", "hull([Fixed(1.5), Fixed(2.0)])"]))
    file = get(ENV, "USERV", ""); N = uppercasefirst(n)
    println("\n======== $n$file")
    mod(N, read(joinpath(@__DIR__, "../user/$n$file.jl"), String); n = 6000) || continue
    Core.eval(Main, Meta.parse("using Main.$N")); for c in calls; run(c); end
end
