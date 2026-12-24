#-- using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- load
t = TraitCSV.read("visit1.csv");
#-- a column by a dot
t.conc
#-- a column by a symbol
t[:conc]
#-- a column that is not there
t["concentration"]
#-- the summary
summary_text(t)
#-- a histogram of a column with missing cells
hist(t["conc"])
#-- floats of a column with missing cells
floats(t, "conc")
#-- rows by a mask
t[t["group"] .== "low", :]
#-- rows without missing cells
dropmissing(t)
#-- a scatter with missing cells
scatter(t["hour"], t["conc"])
#-- what can be done with a table
names(TraitTables)
#-- help on hist
?hist
#-- help on TraitCSV.read
?TraitCSV.read
#-- what a column offers
operations(t["conc"])
#-- a problem out of place
f(u, p, t) = -p * u
#-- a scalar problem
prob = ODEProblem(f, 2.0, (0.0, 24.0), 0.1)
#-- solved
sol = solve(prob, Tsit5());
#-- at a time
sol(12.0)
#-- the default algorithm
solve(prob);
#-- plot the solution
lines(sol)
#-- parameters with names
g!(du, u, p, t) = (du[1] = -p.k * u[1]; nothing)
#-- named
sol = solve(ODEProblem(g!, [2.0], (0.0, 24.0), (; k = 0.1)), Tsit5(); saveat = 1.0);
#-- its values
sol.u[end]
#-- a wrong name in the right-hand side
h!(du, u, p, t) = (du[1] = -p.kk * u[1]; nothing)
#-- raises
solve(ODEProblem(h!, [2.0], (0.0, 24.0), (; k = 0.1)), Tsit5());
#-- integers as the start
solve(ODEProblem(g!, [2], (0, 24), (; k = 0.1)), Tsit5());
#-- a missing file
TraitCSV.read("none.csv")
