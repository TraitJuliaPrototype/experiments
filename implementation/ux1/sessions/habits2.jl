#-- using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- parameters with names
g!(du, u, p, t) = (du[1] = -p.k * u[1]; nothing)
#-- a problem
prob = ODEProblem(g!, [2.0], (0.0, 24.0), (; k = 0.1));
#-- solved
sol = solve(prob, Tsit5());
#-- at a time
sol(12.0)
#-- the default algorithm
solve(prob);
#-- plot the solution
lines(sol)
#-- its first component
sol[1, :]
#-- its size
length(sol)
#-- saved each hour
solve(prob, Tsit5(); saveat = 0.0:1.0:24.0);
#-- other parameters
remake(prob; p = (; k = 0.2));
#-- a plot shown at the prompt
f = lines([0.0, 1.0], [1.0, 2.0])
#-- help on make_executable's twin
?ODEProblem
#-- help on a column
?floats
#-- names of the plots
names(TraitMakie)
