#-- using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- one
a = 1
#-- two
f(x) = x + a
#-- wrong
error("x")
#-- three
f(2)
#-- inputs
foreach(i -> println(i.n, " ", i.ran, " ", i.text), TraitWorld._prompt_inputs())
