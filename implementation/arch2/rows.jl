# the tier's rows, numbered as DROP and KEEP number them: the piece that asked first, the declaration
ENV["TIER"] = "off"; include("tier.jl")
for (p, f, M, ex) in DECLS; println(p, "\t", replace(string(ex), r"\s+" => " ")); end
for (p, X, sig, rt) in CTORS; println(p, "\t", sig, " -> ", rt); end
