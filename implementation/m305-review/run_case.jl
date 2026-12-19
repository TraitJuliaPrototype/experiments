# m305 review (E-629): run one probe case (cases/<case>.jl, on the stage's trait, ../m305/cases/common.jl) in this
# process: its root call, then the members of the sets the library holds an answer for, and for `gnext`'s instances
# the calls their cached code leaves to dispatch at a method at the set (`gtwice`, `htwice`, `down`). With
# JULIA_MEMBER_CHECKS_REPORT=2 (julia m305) the runtime prints each decision on a member noted with no answer.
#     julia --project=<TraitWorld> run_case.jl <case>
const CASE = ARGS[1]
include(joinpath(@__DIR__, "..", "m305", "cases", "common.jl"))
include(joinpath(@__DIR__, "cases", CASE * ".jl"))
println("case $CASE: start"); flush(stdout)
t = time()
try
    v = Base.invokelatest(act)
    println("value: ", v)
catch err
    msg = replace(sprint(showerror, err), '\n' => ' ')
    println("raised: ", typeof(err), ": ", first(msg, 300))
end
println("time: ", round(time() - t, digits = 2), " s")
function allanswers()
    lock(TraitWorld._CHECKED_LOCK)
    try
        return Any[(k[1], k[2], v === nothing ? :passed : :failed) for (k, v) in TraitWorld._CHECKED
                   if k isa Tuple && !(v isa TraitWorld.InProgress) && parentmodule(k[2]) === Main]
    finally
        unlock(TraitWorld._CHECKED_LOCK)
    end
end
as = sort!(allanswers(); by = x -> length(string(x[1])))
for (T, X, a) in as
    println("answer: ", T, " at ", nameof(X), " ", a)
end
println("answers: ", length(as), " (", count(x -> x[3] === :passed, as), " passed, ", count(x -> x[3] === :failed, as),
        " failed); the longest member ", isempty(as) ? 0 : maximum(x -> length(string(x[1])), as), " characters")
# the calls at a method at the set that the cached code of gnext's instances leaves to dispatch
const ATSET = Set{Symbol}([:gtwice, :htwice, :down])
function dyncalls(mi, ci)
    inf = ci.inferred
    src = inf isa Core.CodeInfo ? inf :
          (inf isa String || inf isa Vector{UInt8}) ? (try ccall(:jl_uncompress_ir, Ref{Core.CodeInfo}, (Any, Any, Any), mi.def, ci, inf) catch; nothing end) : nothing
    src isa Core.CodeInfo || return "no source ($(typeof(inf)))"
    n = 0
    for st in src.code
        if Meta.isexpr(st, :call) && !isempty(st.args)
            f = st.args[1]
            f isa GlobalRef && f.name in ATSET && (n += 1)
        end
    end
    return "$n dynamic call(s) at a method at the set"
end
for m in methods(gnext), mi in Base.specializations(m)
    mi isa Core.MethodInstance || continue
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing
        println("code: gnext at ", mi.specTypes.parameters[2], " (owner ", ci.owner === nothing ? "native" : typeof(ci.owner),
                "): ", dyncalls(mi, ci))
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
end
println("case $CASE: done"); flush(stdout)
