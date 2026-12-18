# The Opus review of FT-A3 (e): P5, a check nested in a check. Does a closed check expand a generated function (so that
# its generator, run while the outer check infers, can start a check of its own)?
const CC = Base.Compiler
say(xs...) = (println(xs...); flush(stdout))
module Nest
const CC = Base.Compiler
const seen = Any[]
inner_target(v::Vector{Any}) = abs(v[1])
const INNER = Ref{Any}(nothing)
@generated function gen(x)
    push!(seen, (:ran, CC.CLOSED_ACTIVE[] isa CC.ClosedCheck))
    a = CC.CLOSED_ACTIVE[]
    if a isa CC.ClosedCheck
        r = try
            world = ccall(:jl_get_world_counter, UInt, ())
            mi = INNER[]
            errs = CC.closed_check(Any[mi], world, nothing)[1]
            (length(errs), CC.CLOSED_ACTIVE[] === a)
        catch e
            sprint(showerror, e)[1:min(end, 300)]
        end
        push!(seen, r)
    end
    return :(x)
end
outer(v::Vector{Any}) = gen(1) + abs(v[1])
outer2(v::Vector{Any}) = 1 + abs(v[1])
end
instance(f, T, world = Base.get_world_counter()) =
    CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, world))::Core.MethodMatch)
Nest.INNER[] = instance(Nest.inner_target, (Vector{Any},))
world = Base.get_world_counter()
e1 = CC.closed_check(Any[instance(Nest.outer, (Vector{Any},), world)], world, nothing)[1]
e2 = CC.closed_check(Any[instance(Nest.outer2, (Vector{Any},), world)], world, nothing)[1]
say("P5 nest: julia ", Base.GIT_VERSION_INFO.commit_short, "; the generator: ", Nest.seen, "; the outer's faults ", length(e1),
    " against ", length(e2), " without the nested check; register after ", CC.CLOSED_ACTIVE[])
for (w, e) in e1
    say("  outer fault: ", first(replace(sprint(show, e), "\n" => " "), 300))
end
