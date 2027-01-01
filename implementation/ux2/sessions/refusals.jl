#-- using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
#-- the struct
struct Visit
    group::String
    hour::Int
    conc::Option{Float64}
end
#-- a misspelt name in main
main1(args::Vector{String}) = (d = TraitCSV.raed(args[1], Visit); 0)
#-- its binary
make_executable(main1, "m1")
#-- the schema left out of the program
main2(args::Vector{String}) = (t = TraitCSV.read(args[1]); println(unique(t.group)); 0)
#-- its binary 2
make_executable(main2, "m2")
#-- map with a function that maps (finding 739)
function covs(path)
    d = dropmissing(TraitCSV.read(path, Visit), :conc)
    r = map(g -> (s = d[d.group .== g, :]; cov(s.hour, log.(s.conc))), unique(d.group))
    println(r[1] + 1)
end
#-- a main 3
main3(args::Vector{String}) = (covs(args[1]); 0)
#-- its binary 3
make_executable(main3, "m3")
#-- a message by @error (finding 738)
main4(args::Vector{String}) = (@error "the file is not right" file = args[1]; 1)
#-- its binary 4
make_executable(main4, "m4")
#-- run 4
run(ignorestatus(`./m4 visit2.csv`))
#-- a mask on the cells (finding 736)
t = TraitCSV.read("visit1.csv", Visit)
#-- what is left
t.conc[.!ismissing.(t.conc)]
#-- the logarithm with gaps
log.(t.conc)
#-- a fit without dropmissing
mean(t.conc)
