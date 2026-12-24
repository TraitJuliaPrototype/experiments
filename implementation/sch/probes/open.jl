# open.jl: what the typed path leaves open, each in one case: a wrong column name before the program runs, a doubled quote in a
# quoted cell, a cell type declared after a refused read, a schema's table that gets a new column
using TraitWorld, TraitCSV, TraitTables
struct Visit; group::String; hour::Int; conc::Union{Missing, Float64}; end
show1(name, f) = println(name, ": ", try; f() catch e; first(split(string(nameof(typeof(e)), ": ", sprint(showerror, e)), '\n')) end)
wrong(t) = length(t.dose)
right(t) = length(t.conc)
show1("t.conc fully typed", () -> isfullytyped(fully_typed(right, (Table{Visit},))))
r = fully_typed(wrong, (Table{Visit},)); println("t.dose (no such column) fully typed: ", isfullytyped(r)); println(sprint(show, MIME"text/plain"(), r))
show1("a doubled quote", () -> repr(TraitCSV.parse("a\n\"say \"\"hi\"\" now\"\n").a[1]))
struct Dose; mg::Float64; end
struct D; d::Dose; end
show1("before the membership", () -> TraitCSV.parse("d\n1\n", D))
Base.tryparse(::Type{Dose}, s::AbstractString) = (x = tryparse(Float64, s); x === nothing ? nothing : Dose(x))
@implement CSVCell Dose
show1("after it", () -> TraitCSV.parse("d\n1\n", D).d)
t = TraitCSV.parse("group,hour,conc\na,1,2\n", Visit)
show1("addcolumn! to a table with a schema", () -> addcolumn!(t, "x", [1]))
