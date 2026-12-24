#-- using
using TraitWorld, TraitCSV, TraitTables
#-- look
t = TraitCSV.read("visit1.csv");
#-- the schema
@schema Visit t
#-- load
t = TraitCSV.read("visit1.csv", Visit);
#-- a column there is not
t.dose
#-- a function of it
total(path) = sum(skipmissing(TraitCSV.read(path, Visit).dose))
#-- asked
fully_typed(total, (String,))
#-- a main
main(args::Vector{String}) = (println(isempty(args) ? 0.0 : total(args[1])); 0)
#-- trimmed
make_executable(main, "raise-small")
#-- quick
make_executable(main, "raise-quick"; quick = true)
#-- a main that can only raise
main(args::Vector{String}) = (println(total("visit1.csv")); 0)
#-- trimmed
make_executable(main, "raise-small")
#-- put right
total(path) = sum(skipmissing(TraitCSV.read(path, Visit).conc))
#-- trimmed
make_executable(main, "raise-small")
#-- it runs
run(`./raise-small`)
