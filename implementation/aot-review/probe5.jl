# Review probe on a demonstrator (G-6, open issue 273): TraitTables, whose table program builds with 0 errors
# (E-565), in programs that hand it columns of types the package never saw. Each program's own code makes only
# calls at concrete types. The verdict is `fully_typed`'s at main, the closed build's own check.
using TraitWorld, TraitTables
using TraitTables.TableCore
function rep(name, f)
    try
        r = fully_typed(f, (Vector{String},))
        println("== ", name, " | closed: ", isfullytyped(r), " | refusals: ", length(r.refusals))
        for x in r.refusals[1:min(end, 2)]; println("     REFUSAL ", first(replace(x, "\n" => " "), 230)); end
    catch e
        println("== ", name, " | ERROR ", first(sprint(showerror, e), 500))
    end
    flush(stdout)
end
base() = (t = TableCore.emptytable(); addcolumn!(t, "x", [0.5, 1.5]); addcolumn!(t, "s", ["a", "b"]); t)
mainA(args::Vector{String}) = (t = base(); length(TraitTables.summary_text(t)))
mainB(args::Vector{String}) = (t = base(); addcolumn!(t, "a", Any[1, 2.0]); length(TraitTables.summary_text(t)))
mainC(args::Vector{String}) = (t = base(); addcolumn!(t, "r", Real[1, 2.0]); length(TraitTables.summary_text(t)))
mainD(args::Vector{String}) = (t = base(); addcolumn!(t, "u", Union{Missing, Float64}[1.0, missing]); length(TraitTables.summary_text(t)))
mainE(args::Vector{String}) = (t = base(); addcolumn!(t, "b", BigFloat[1, 2]); length(TraitTables.summary_text(t)))
mainF(args::Vector{String}) = (t = base(); addcolumn!(t, "c", Complex{Float64}[1, 2]); length(TraitTables.summary_text(t)))
struct Ramp; n::Int; end
Base.eltype(::Type{Ramp}) = Float64
@implement Column{Float64} Ramp begin
    nrows(c) = c.n
    cell(c, i) = Float64(i)
end
mainH(args::Vector{String}) = (t = base(); addcolumn!(t, "ramp", Ramp(2)); length(TraitTables.summary_text(t)))
struct Money; cents::Int; end
mainI(args::Vector{String}) = (t = base(); addcolumn!(t, "m", [Money(1), Money(2)]); length(TraitTables.summary_text(t)))
struct Cents <: Real; c::Int; end
mainJ(args::Vector{String}) = (t = base(); addcolumn!(t, "c", [Cents(1), Cents(2)]); length(TraitTables.summary_text(t)))
mainK(args::Vector{String}) = (t = base(); addcolumn!(t, "v", [[1.0], [2.0]]); length(TraitTables.summary_text(t)))
mainL(args::Vector{String}) = (t = base(); addcolumn!(t, "t", [(1, "a"), (2, "b")]); length(sprint(show, MIME"text/plain"(), t)))
mainM(args::Vector{String}) = (t = base(); length(sprint(show, MIME"text/plain"(), sortby(t, "x"))))
for (n, f) in ("A the package's own column types (Float64, String)" => mainA,
               "B + a Vector{Any} column" => mainB, "C + a Vector{Real} column" => mainC,
               "D + a Vector{Union{Missing, Float64}} column" => mainD, "E + a Vector{BigFloat} column" => mainE,
               "F + a Vector{ComplexF64} column" => mainF, "H + the program's own column type" => mainH,
               "I + a column of the program's own struct" => mainI, "J + a column of the program's own Real, no Float64 method" => mainJ,
               "K + a column of vectors" => mainK, "L + a column of tuples, shown" => mainL, "M sortby and show" => mainM)
    rep(n, f)
end
println("done")
