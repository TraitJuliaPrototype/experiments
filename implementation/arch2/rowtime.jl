# How long each row of the tier takes to enter, in order (a row is printed before it is entered).     SETTING=off julia rowtime.jl
ENV["TIER"] = "off"; include("tier.jl")
late(r) = r[2] === :iterate && occursin("AbstractDict", string(r[4]))          # (given up after eight minutes in round 6: last)
for (p, f, M, ex) in vcat(filter(!late, DECLS), filter(late, DECLS))
    print(ex, "\t"); flush(stdout)
    t = @elapsed try Core.eval(M, Expr(:macrocall, GlobalRef(TraitWorld, Symbol("@declare")), LineNumberNode(1, :tier), ex)) catch e; print(first(replace(sprint(showerror, e), r"\s+" => " "), 300)) end
    println("\t", round(t, digits = 2), " s"); flush(stdout)
end
