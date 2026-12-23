# Gate (finding 465; compiler §4.8): an application whose bound is another parameter asks a set the parameter names. `Col`
# names no set; `Col{Q,V}` with `V<:AbstractVector{<:E}` asks `Q`. `coltype(Vector{HT})` raises while `HT` is no member of
# `Q`, and is right after `@implement Q HT`; on julia m424 751b8964a9 and on `next` the process ends there with signal 4
# ("Unreachable reached"). Then the membership is taken back, and each application raises again. Each case in a process of its own.
#     julia --project=<TraitWorld> n192_bound_by_parameter.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project())
const PROG = joinpath(@__DIR__, "..", "m424-review", "prog", "cases.jl")
const CASES = split("user_type_arg user_two user_symtype user_union_app user_dependent_super user_kw param_col param_direct param_dynamic param_super param_symmetric param_col_nospec")
outs = asyncmap(c -> (b = IOBuffer(); p = run(pipeline(ignorestatus(`$J --startup-file=no --project=$P $PROG $c`); stdout = b, stderr = devnull)); (success(p), String(take!(b)))), CASES; ntasks = 4)
fails = String[]
for (c, (ok, s)) in zip(CASES, outs)
    good = ok && endswith(rstrip(s), "right"); println(good ? "PASS " : "FAIL ", rstrip(s), ok ? "" : "  the process ended"); good || push!(fails, c)
end
isempty(fails) || (println("n192_bound_by_parameter: FAILED: ", join(fails, ", ")); exit(1))
println("n192_bound_by_parameter: OK")
