using TraitCSV, TraitTables, TraitWorld, Statistics

groupmeans(d) = [mean(d.conc[d.group .== g]) for g in unique(d.group)]

function report(path)
    d = dropmissing(TraitCSV.read(path), :conc)
    for (g, m) in zip(unique(d.group), groupmeans(d))
        println(g, ": ", round(m; digits = 3))
    end
end

main(args::Vector{String}) = report(args[1])

main(["visit1.csv"])

make_executable(main, "report-any")
