# pkgcheck.jl: the package check of each port's trait modules (check_fully_typed(M; own = true)): how many of its methods are
# not fully typed; run in this stage's root and in one of links to the ports at `unified`, and compared
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations
# the check of PlotCore raises in `_builtin_test` (a type test in which no stand-in is found): say where, and go on
let W = TraitWorld, w = Base.get_world_counter()
    Core.eval(W, :(function _branch_test!(res::_WalkResult, src, spt, gsrc, i::Int, @nospecialize(cond), loc, world)
        try
            Base.invoke_in_world($w, _branch_test!, res, src, spt, gsrc, i, cond, loc, world)
        catch e
            e isa ArgumentError || rethrow()
            st = cond isa Core.SSAValue ? src.code[cond.id] : cond
            println("RAISED at ", loc, ": ", st, " args ", st isa Expr ? [CC.argextype(a, src, spt) for a in st.args[2:end]] : ())
        end
    end))
end
O = TraitDifferentialEquations.ODECore; A = O.TraitArrayTools
for M in (TraitTables.TableCore, TraitCSV.CSVCore, TraitMakie.PlotCore, A, O)
    r = check_fully_typed(M; own = true)
    s = sprint(show, MIME"text/plain"(), r)
    println("== ", nameof(M), ": ", first(split(s, '\n')))
    println(join(["   " * l for l in split(s, '\n')[2:end]], "\n"))
end
