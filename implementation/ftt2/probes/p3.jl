# FT-T2 probe P3 (after the Opus review): the programs of rows N9 and N11 at their checks: the verdict and its message (H1);
# N11's check gives a verdict, no stack overflow (H2); and a program that calls a method at the trait with a box (an
# argument at the trait, an existential: allowed)
using TraitWorld
rows = joinpath(ARGS[1], "implementation", "must-refuse", "rows")
for f in ("n9_box_binds_same_type.jl", "n11_box_check_overflows.jl")
    r = include(joinpath(rows, f))
    include_string(Main, r.package); include_string(Main, r.program)
    P = Base.invokelatest(getglobal, Main, r.check[2] isa Symbol ? r.check[2] : Symbol(match(r"let P = (\w+)", r.check[2]).captures[1]))
    rep = try Base.invokelatest(fully_typed, Base.invokelatest(getglobal, P, :main), (Vector{String},)) catch e; e end
    println("== ", r.id, ": ", rep isa Exception ? sprint(showerror, rep)[1:min(end, 600)] : "fully typed " * string(Base.invokelatest(isfullytyped, rep)))
    rep isa Exception || println(first(sprint(show, MIME"text/plain"(), rep), 1500))
end
module P3
using TraitWorld
sq(x::Arithmetic) = one(x)
main(args::Vector{String}) = (sq(Dynamic{Arithmetic}(length(args))); 0)
end
rep = fully_typed(P3.main, (Vector{String},))
println("== an argument at the trait, a box: fully typed ", isfullytyped(rep))
