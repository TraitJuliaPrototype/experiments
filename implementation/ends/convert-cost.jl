# convert-cost.jl: 2000 definitions of a method of `convert`, no trait in them, with the five ports loaded (convert-cost.sh: base and stage by turns, instructions)
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations
for i in 1:2000; Core.eval(Main, Meta.parse("struct PS$i end")); end
ex = [Meta.parse("Base.convert(::Type{PS$i}, x::Int) = PS$i()") for i in 1:2000]
t = [@elapsed(Core.eval(Main, e)) for e in ex]; println("median us ", 1e6*sort(t)[1000])
