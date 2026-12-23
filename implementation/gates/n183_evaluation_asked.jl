# Gate (findings 443, 468; compiler §4.8): an evaluation at compile time that asked for a membership is not used. The set is
# hidden in the constant: six tuples deep, behind a `TypeName`, in a vector read by code that asserts `:foldable`. Each case
# of `../m424-review/prog/cases.jl` through "no member, a member, ended, a member again", in a process of its own.
#     julia --project=<TraitWorld> n183_evaluation_asked.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project())
const PROG = joinpath(@__DIR__, "..", "m424-review", "prog", "cases.jl")
const CASES = split("const_depth6 const_typename const_typename2 const_foldable_vec user_datatype_name")
outs = asyncmap(c -> (b = IOBuffer(); p = run(pipeline(ignorestatus(`$J --startup-file=no --project=$P $PROG $c`); stdout = b, stderr = devnull)); (success(p), String(take!(b)))), CASES; ntasks = 4)
fails = String[]
for (c, (ok, s)) in zip(CASES, outs)
    good = ok && endswith(rstrip(s), "right"); println(good ? "PASS " : "FAIL ", rstrip(s), ok ? "" : "  the process ended"); good || push!(fails, c)
end
isempty(fails) || (println("n183_evaluation_asked: FAILED: ", join(fails, ", ")); exit(1))
println("n183_evaluation_asked: OK")
