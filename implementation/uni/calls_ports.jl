# E-1012: the entries of the ports that pass both readings, called at unions, each against the plain computation beside it.      julia calls_ports.jl
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
const TC = TraitTables.TableCore; const CC = TraitCSV.CSVCore; const PC = TraitMakie.PlotCore
named(N) = only(m for m in Base.loaded_modules_array() if nameof(m) === N); const TA = named(:TraitArrayTools); const OC = named(:ODECore)
function c(name, U, f, want)
    say(g) = try x = Base.invokelatest(g); (x, first(replace(string(typeof(x), " ", repr(x)), r"\s+" => " "), 200)) catch e; (e, string("RAISES ", first(replace(sprint(showerror, e), r"\s+" => " "), 200))) end
    (x, a), (y, b) = say(f), say(want)
    println("CALL\t", name, "\t", U, "\t", isequal(x, y) && typeof(x) === typeof(y) ? "as plain" : "DIFFERS", "\t", a, isequal(x, y) && typeof(x) === typeof(y) ? "" : "\tplain: " * b); flush(stdout)
end
const MF = Union{Missing,Float64}; const IS = Union{Int,String}; const FF = Union{Float64,Float32}; const IFl = Union{Int,Float64}
for (U, a, b, d) in ((MF, 1.5, missing, 0.5), (IS, 3, "x", 2))
    v = U[a, b, d]; n(name, f, w) = c("TableCore.$name", U, f, w); t() = TC.addcolumn!(TC.addcolumn!(TC.emptytable(), "v", v), "k", [2, 3, 1])
    n("nrows", () -> TC.nrows(v), () -> 3); n("cell", () -> isequal(TC.cell(v, 2), b), () -> true); n("addcolumn!, column", () -> TC.column(t(), "v"), () -> v); n("columnsof", () -> length(TC.columnsof(t())), () -> 2)
    n("ncol, nrow, colnames, colindex", () -> (TC.ncol(t()), TC.nrow(t()), TC.colnames(t()), TC.colindex(t(), "k")), () -> (2, 3, ["v", "k"], 2))
    n("rows", () -> TC.column(TC.rows(t(), [3, 2]), "v"), () -> v[[3, 2]]); n("head", () -> TC.column(TC.head(t(), 2), "v"), () -> v[1:2]); n("sortby another", () -> TC.column(TC.sortby(t(), "k"), "v"), () -> v[[3, 1, 2]])
    n("sortby it", () -> TC.column(TC.sortby(t(), "v"), "v"), () -> sort(v)); n("floats(c, true)", () -> TC.floats(v, true), () -> Float64[x for x in v if x !== missing]); n("floats(c)", () -> TC.floats(v), () -> Float64[x for x in v])
    n("summarize", () -> (s = TC.summarize(v, "v"); (s.n, s.nmissing, s.numeric)), () -> (3, count(ismissing, v), !any(x -> x isa String, v))); n("describe", () -> length(TC.describe(t())), () -> 2)
    n("celltypetext", () -> TC.celltypetext(v), () -> U === MF ? "Union{Missing, Float64}" : string(U)); n("cellstring", () -> TC.cellstring(v, 2), () -> string(b))
end
c("CSVCore.emptylike(Vector{T})", IFl, () -> CC.emptylike(IFl[1]), () -> IFl[]); c("CSVCore.emptylike(Vector{Union{Missing,T}})", "Union{Missing,Int,Float64}", () -> CC.emptylike(Union{Missing,Int,Float64}[1]), () -> Union{Missing,Int,Float64}[])
c("CSVCore.addtype!", IFl, () -> length(CC.addtype!(CC.CSVColumn[], IFl[])), () -> 1); c("CSVCore.addfield!", MF, () -> (f = CC.Fields("S"); CC.addfield!(f, "a", "x", MF[]); length(f.cols)), () -> 1)
c("PlotCore.nvalues", IFl, () -> PC.nvalues(IFl[1, 2.5]), () -> 2); c("PlotCore.value", IFl, () -> PC.value(IFl[1, 2.5], 1), () -> 1.0)
let A() = TA.DiffEqArray(Vector{FF}[FF[1.5, 2.5f0], FF[3.5f0, 4.5]], [0.0, 1.0]), n(name, f, w) = c("TraitArrayTools.$name", FF, f, w)
    n("DiffEqArray{E}", () -> length(TA.DiffEqArray{FF}(Vector{FF}[FF[1.5]], [0.0])), () -> 1); n("DiffEqArray(u, t)", () -> A().u, () -> Vector{FF}[FF[1.5, 2.5f0], FF[3.5f0, 4.5]])
    n("DiffEqArray at Union{Int,Float64}", () -> TA.DiffEqArray(Vector{IFl}[IFl[1, 2.5]], [0.0]).u, () -> [[1.0, 2.5]])
    n("times", () -> TA.times(A()), () -> [0.0, 1.0]); n("state", () -> TA.state(A(), 2), () -> FF[3.5f0, 4.5]); n("component", () -> TA.component(A(), 1), () -> FF[1.5, 3.5f0]); n("A[i, :]", () -> A()[2, :], () -> FF[2.5f0, 4.5]); n("A[i, k]", () -> A()[1, 2], () -> 3.5f0)
    n("A[:, k]", () -> A()[:, 1], () -> FF[1.5, 2.5f0]); n("length", () -> length(A()), () -> 2); n("plotpoints", () -> TA.plotpoints(A(), 1), () -> [0.0 1.5; 1.0 3.5])
end
# ODECore: what holds a problem and its solution, with the state's type, and the parameters', at a union
let P = IS, p = P[1, "x"], f(du, u, p, t) = (du[1] = -u[1]; nothing), prob = OC.ODEProblem(f, [1.0], (0.0, 1.0), p), n(name, f, w) = c("ODECore.$name", "P=Vector{$P}", f, w)
    s = TraitDifferentialEquations.solve(prob, TraitDifferentialEquations.Tsit5())
    n("solve, u at the end", () -> isapprox(s.u[end][1], exp(-1); rtol = 1e-3), () -> true); n("times", () -> OC.times(s) == s.t, () -> true); n("state_values", () -> OC.state_values(s) == s.u[end], () -> true); n("parameter_values", () -> OC.parameter_values(s), () -> p)
    n("current_time", () -> OC.current_time(s), () -> 1.0); n("sol[i, :]", () -> s[1, :] == [x[1] for x in s.u], () -> true); n("sol[:, k]", () -> s[:, 1], () -> [1.0]); n("length", () -> length(s) == length(s.t), () -> true)
    n("show(sol)", () -> occursin("ODESolution", sprint(show, s)) || !isempty(sprint(show, s)), () -> true); n("show(prob)", () -> !isempty(sprint(show, MIME"text/plain"(), prob)), () -> true); n("system", () -> (OC.system(prob); true), () -> true); n("mass_matrix", () -> (OC.mass_matrix(prob); true), () -> true)
    n("problem_callbacks", () -> (OC.problem_callbacks(prob); true), () -> true); n("rhs_function", () -> (OC.rhs_function(prob); true), () -> true); n("rhs!", () -> (du = [0.0]; OC.rhs!(prob, du, [2.0], 0.0); du), () -> [-2.0]); n("variable_index", () -> OC.variable_index(s, :x), () -> nothing)
end
let n(name, f, w) = c("ODECore.$name", FF, f, w)
    n("ODEProblem", () -> (OC.ODEProblem((du, u, p, t) -> nothing, FF[1.5, 2.5f0], (0.0, 1.0), 1); true), () -> true)
    n("Tsit5Steps{T}()", () -> (OC.Tsit5Steps{FF}(); true), () -> true)
    n("solve at u0 of a union (refused by the reading)", () -> (TraitDifferentialEquations.solve(OC.ODEProblem((du, u, p, t) -> (du .= .-u; nothing), FF[1.5, 2.5f0], (0.0, 1.0), 1), TraitDifferentialEquations.Tsit5()); true), () -> true)
end
