# One small loop: a document of 300 tables, printed by the original, by the port through its plain layer (with the conversion of the tree), and by the
# trait layer alone (the tree converted before).     SETTING=off julia speed.jl
using TraitWorld
Base.with_logger(() -> (include("../tier.jl"); include("trait.jl"); include("plain.jl")), Base.CoreLogging.NullLogger())
const O = Base.TOML.Printer; const D = TOMLPrinter; const TT = TraitTOML
best(f) = (f(); minimum(@elapsed(f()) for _ in 1:15) * 1e3)
const doc = Dict{String,Any}("table$i" => Dict{String,Any}("name" => "n$i", "n" => i, "x" => i / 3, "xs" => collect(1:10), "sub" => Dict{String,Any}("ok" => true, "key with space" => "a\tb")) for i in 1:300)
const tree = D.table(D.Tree(identity, IdSet{Any}(), IdSet{Any}()), doc)
@assert sprint(O.print, doc) == sprint(D.print, doc) || println("(the order of the keys differs)")
p(a...) = println(join(a, "\t"))
p("ms, best of 15", "original", "plain layer", "trait layer alone")
p("300 tables", (round(best(f), digits = 2) for f in (() -> sprint(O.print, doc), () -> sprint(D.print, doc), () -> sprint(TT.print_toml, tree)))...)
