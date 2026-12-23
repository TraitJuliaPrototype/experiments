# Gate (finding 472; compiler §4.8): an application with several bounds, one of them met without a membership. `D{Nothing,HT}`
# with `struct D{T<:Union{Nothing,Q},S<:Q}` is a type while `HT` is a member of `Q`, and raises in the world before the
# membership and after its end. On julia m424 f428b3f1cd inference meets `Nothing <: Union{Nothing,Q}`, records nothing,
# asks no further bound and gives `Type{D{Nothing,HT}}`, a constant: the caller keeps the type for good. Each case in a
# process of its own.
#     julia --project=<TraitWorld> n194_several_bounds.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename()); const P = dirname(Base.active_project())
const D = joinpath(@__DIR__, "..", "m424-review", "prog")
const CASES = split("several_nothing several_set several_param several_plain several_real several_last several_member union_bound union_bound_nothing isa_union")
one(c) = (b = IOBuffer(); p = run(pipeline(ignorestatus(c); stdout = b, stderr = devnull)); (success(p), String(take!(b))))
outs = asyncmap(c -> one(c == "worlds" ? `$J --startup-file=no --project=$P $(joinpath(D, "several.jl"))` : `$J --startup-file=no --project=$P $(joinpath(D, "cases.jl")) $c`), ["worlds"; CASES]; ntasks = 4)
fails = String[]
for (c, (ok, s)) in zip(["worlds"; CASES], outs)
    good = ok && endswith(rstrip(s), c == "worlds" ? "OK" : "right"); println(good ? "PASS " : "FAIL ", rstrip(s), ok ? "" : "  exit not 0"); good || push!(fails, c)
end
isempty(fails) || (println("n194_several_bounds: FAILED: ", join(fails, ", ")); exit(1))
println("n194_several_bounds: OK")
