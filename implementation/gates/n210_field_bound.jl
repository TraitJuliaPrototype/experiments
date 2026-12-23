# Gate (finding 440; compiler §4.8): what a field asks of an open set, the application asks, and the field's type rests on
# no membership. `struct Node{T}; v::Union{Nothing,Fi{T}} end` with `Fi{T<:Q}`: `Node{HT}` raises while `HT` is no member
# of `Q`, and the same line works after `@implement Q HT`. On `next` e3ca681860 `Node{HT}` has the field `Union{}` for good.
# Each condition of `../m440/cases.jl` through "no member, a member, the older world, ended, a member again", each in a
# process of its own; the messages; the places that make a type with no application; tasks beside a declaration.
#     julia --project=<TraitWorld> n210_field_bound.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project()); const D = joinpath(@__DIR__, "..", "m440")
const CASES = split("union shape_union shape_nested tree self mutual byparam lower2 fieldsuper dynamic param_shape fieldtype isa value freeinst plainbound setgiven never freevar given")
const RUNS = [[(c, `$J --startup-file=no --project=$P $D/probe.jl $c plain`) for c in CASES]; [(f, `$J --startup-file=no --project=$P $D/$f.jl`) for f in ("errors", "places", "worlds")]]
outs = asyncmap(((n, c),) -> (b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = devnull)); (success(p), String(take!(b)))), RUNS; ntasks = 4)
fails = String[]
for ((n, _), (ok, s)) in zip(RUNS, outs)
    good = ok && !occursin("WRONG", s) && occursin("right", s); println(good ? "PASS " : "FAIL ", n); good || (println("    ", replace(rstrip(s), "\n" => "\n    ")); push!(fails, n))
end
isempty(fails) || (println("n210_field_bound: FAILED: ", join(fails, ", ")); exit(1))
println("n210_field_bound: OK")
