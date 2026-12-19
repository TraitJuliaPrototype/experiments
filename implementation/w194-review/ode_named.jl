# W-194 review (item 2): why the ODE program's build report has 3 flows more on the fix than on `next`. The ODE program
# (../../w135/apps/ode.jl) is loaded in a session and its `main` run through `typeinf_ext_toplevel` as a trimmed
# build's queue (TRIM_SAFE), with the closed build's report (`JULIA_CLOSED_BUILD_REPORT=1`). The compiler's functions
# are redefined in this session's world, which the call runs in, to print what the queue names:
# - on the fix, `report_named_instances` prints every instance an invoke named, followed or left;
# - on `next`, `signature_depth` prints each signature the bound by four depths is asked about (its top call), and the
#   queue's `append!` marks where a queue starts. The rule of `next` is then applied to the list (named_bound.jl).
# Each named line carries its signature's depth, by `next`'s function.
#     julia --trim=safe --experimental --project=../w156/env_demo ode_named.jl   (a process of a trimmed build: --trim)
const CC = Base.Compiler
const ODE_APP = joinpath(@__DIR__, "..", "w135", "apps", "ode.jl")
function sigdepth(@nospecialize(t), d::Int = 0)
    d > 32 && return d
    t isa Union && return max(sigdepth(t.a, d), sigdepth(t.b, d))
    t isa UnionAll && return sigdepth(t.body, d)
    Base.isvarargtype(t) && return sigdepth(Base.unwrapva(t), d)
    t isa DataType || return d
    m = d
    for p in t.parameters
        m = max(m, sigdepth(p, d + 1))
    end
    return m
end
if isdefined(CC, :follow_named_instance)
    @eval CC function report_named_instances(queue::CompilationQueue)
        isempty(queue.named) && return nothing
        Core.println(Core.stderr, "QUEUE named ", length(queue.named))
        for (_, r) in queue.named
            r = r::SimpleVector
            mi = r[1]::MethodInstance
            Core.println(Core.stderr, "  NAMED ", r[4]::Bool ? "followed" : "left", " depth ", Main.sigdepth(mi.specTypes),
                         " ", mi.def, " :: ", mi.specTypes)
        end
        return nothing
    end
else
    @eval CC function signature_depth(@nospecialize(t), d::Int = 0)
        d == 0 && Core.println(Core.stderr, "  ASKED depth ", Main.sigdepth(t), " :: ", t)
        return Main.sigdepth(t, d)
    end
    @eval CC Base.append!(queue::CompilationQueue, items) = (Core.println(Core.stderr, "QUEUE start"); append!(queue.tocompile, items))
end
include(ODE_APP)
sig = Tuple{typeof(main), Vector{String}}
t = time()
n = try
    length(CC.typeinf_ext_toplevel(Any[Core.svec(Cint, sig)], [Base.get_world_counter()], CC.TRIM_SAFE, false))
catch e
    println(stderr, "the verifier: ", first(split(sprint(showerror, e), '\n')))
    -1
end
println(stderr, "ode_named: typeinf_ext_toplevel ended in ", round(time() - t, digits = 1), " s, ", n,
        " entries; julia ", Base.GIT_VERSION_INFO.commit_short)
