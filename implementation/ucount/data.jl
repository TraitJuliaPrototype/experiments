# writes the two CSV files with gaps that the workloads read
function writedata(dir)
    open(joinpath(dir, "visits.csv"), "w") do io
        println(io, "site,day,count,temp")
        for i in 1:200
            println(io, ("north", "south", "east")[mod1(i, 3)], ",", mod1(i, 30), ",", i % 11 == 0 ? "" : string(mod(7i, 40)), ",", i % 13 == 0 ? "" : string(15 + mod(3i, 20) / 2))
        end
    end
    write(joinpath(dir, "sites.csv"), "site,region\nnorth,A\nsouth,B\neast,\n")
end
