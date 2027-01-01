# the program `report` as a folder to give away, where the packages are compiled for the release's processors
using TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, TraitWorld, Statistics

t = TraitCSV.read("visit1.csv");

# the struct and its definition in one step
@schema Visit t

t = TraitCSV.read("visit1.csv", Visit);

function report(path)
    d = dropmissing(TraitCSV.read(path, Visit), :conc)
    for (g, m) in zip(unique(d.group), groupmeans(d))
        println(g, ": ", round(m; digits = 3))
    end
end

main(args::Vector{String}) = report(args[1])

make_executable(main, "report-app"; bundle = true)

run(`./report-app/bin/report-app visit1.csv`)

run(`du -sh report report-app`)
