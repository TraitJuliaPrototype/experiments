using TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, TraitWorld, Statistics

t = TraitCSV.read("visit1.csv");

# the struct and its definition in one step
@schema Visit t

?TraitCSV.read

t = TraitCSV.read("visit1.csv", Visit);

d = dropmissing(t, :conc);

d.conc[1:3], t.conc[1:3]

# an optional cell is no number
t.conc[1] + 1

vcat(d.conc, t.conc)[1:2]

mean(t.conc)

mean(skipmissing(t.conc))

groupmeans(d) = [mean(d.conc[d.group .== g]) for g in unique(d.group)]

groupmeans(d)

function report(path)
    d = dropmissing(TraitCSV.read(path, Visit), :conc)
    for (g, m) in zip(unique(d.group), groupmeans(d))
        println(g, ": ", round(m; digits = 3))
    end
end

main(args::Vector{String}) = report(args[1])

fully_typed(main)

# without a schema
look(args::Vector{String}) = println(length(TraitCSV.read(args[1]).conc))

make_executable(look, "look")

# quick: no C compiler
make_executable(main, "report-quick"; quick = true)

run(`./report-quick visit1.csv`)

make_executable(main, "report")

run(`./report visit1.csv`)

make_executable(main, "report-app"; bundle = true)

run(`./report-app/bin/report-app visit1.csv`)

run(`du -sh report report-app`)
