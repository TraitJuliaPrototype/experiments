#-- 1 using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- 1 load
t = TraitCSV.read("visit1.csv")
#-- 2 describe
describe(t)
