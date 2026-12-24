# ux1's right-hand side as a user first writes it, without a last line `nothing`: in a session, and as a program.
#     PROG=rhs.jl path.sh rhs <path of the program to make>
using TraitWorld, TraitDifferentialEquations
f!(du, u, p, t) = @. du = -p * u
simulate(c0, k) = solve(ODEProblem(f!, c0, (0.0, 24.0), k), Tsit5())
function main(args::Vector{String})
    sol = simulate([10.0, 5.0], [0.1, 0.2])
    println(Core.stdout, "after a day: ", sol.u[end][1], " ", sol.u[end][2])
    return 0
end
if isempty(ARGS)      # (a build includes this file again: what follows is the session's)
    main(String[]); println("exact: ", 10exp(-2.4), " ", 5exp(-4.8))
else
    make_executable(main, ARGS[1])
end
