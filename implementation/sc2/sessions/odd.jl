#-- using
using TraitWorld, TraitCSV, TraitTables
#-- the files
write("a.csv", "end,conc (µg/L),n\n1,2.5,3\n2,,4\n"); write("b.csv", "n,conc (µg/L),end\n1.5,1,x\n,2,y\n"); write("c.csv", "n,end,conc (µg/L)\n");
#-- three tables
a, b, c = TraitCSV.read.(("a.csv", "b.csv", "c.csv"));
#-- the schema of one
@schema Cells a
#-- a function of it
units(t::Table{Cells}) = sum(skipmissing(t[Symbol("conc (µg/L)")]))
#-- the schema of all
@schema Cells a b c
#-- every file reads with it
[size(TraitCSV.read(f, Cells)) for f in ("a.csv", "b.csv", "c.csv")]
#-- a program
function main(args::Vector{String})
    for f in args
        t = TraitCSV.read(f, Cells)
        println(f, ": ", sum(skipmissing(t.var"conc (µg/L)"); init = 0.0), " ", join(t.end, ","))
    end
    return 0
end
#-- the session
main(["a.csv", "b.csv", "c.csv"])
#-- the samples change
write("a.csv", "end,conc (µg/L),n\nz,7.5,3\n"); rm("b.csv")
#-- quick
make_executable(main, "quick"; quick = true)
#-- trimmed
make_executable(main, "small")
#-- they run
foreach(p -> run(`$p a.csv c.csv`), ("./quick", "./small"))
#-- the struct typed out
struct Cells
    n::Float64
end
#-- a main
main(args::Vector{String}) = (println(sum(TraitCSV.read(args[1], Cells).n)); 0)
#-- quick
make_executable(main, "quick"; quick = true)
#-- it runs
run(`./quick a.csv`)
#-- and made again
@schema Cells a n::Int
#-- a main
main(args::Vector{String}) = (println(sum(TraitCSV.read(args[1], Cells).n)); 0)
#-- quick
make_executable(main, "quick"; quick = true)
#-- it runs
run(`./quick a.csv`)
#-- refused: a name
@schema main a
#-- refused: no value
@schema Empty c
#-- refused: no column
@schema Cells a dose::Int
#-- refused: in a file
write("defs.jl", "@schema Filed a"); include("defs.jl")
#-- refused: in a function
f(t) = @schema Inside t
