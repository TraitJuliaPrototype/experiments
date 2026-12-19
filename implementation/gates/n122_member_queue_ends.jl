# Gate (compiler §10.4; open issue 305): the member queue ends at every member whose operation's code reaches a deeper
# member, and a member that a run uses keeps its check. The queue is bounded as inference bounds a recursion: a member
# noted inside a member's check that is more complex than the member it is compared with on the queue's chain is not
# queued; the call is left to dispatch, which checks the member at its first use. Each case in a process of its own,
# under 3 GB and 120 s (`../w194/guard.jl`):
# - open issue 305's case, `../w194/pattern/p_member.jl`: `use(GW(1))` returns 2;
# - the probes `../m305/cases/direct.jl` and `mutual.jl` (a member one level deeper, directly and through a second
#   family): the root call returns 2, the members within the bound hold an answer, the member past it none;
# - `../m305/cases/used.jl`: a run that goes 8 levels down returns 8, and each of the 9 members it reaches holds an
#   answer;
# - `../m305/cases/fault.jl`: a run of 4 levels returns 4; a run that reaches the member nested 6 levels, whose check
#   fails, raises its `ImplementError` at its use;
# - `../m305/cases/inl_fault2.jl`: a run that reaches the call left past the bound, in code inlined after the checks,
#   raises the member's `ImplementError` where dispatch checks it at its first use;
# - the closed build's rounds at a member whose code stores a member one level deeper at a trait's place,
#   `../w194/pattern/p_rounds.jl`: the build's check of `main` ends.
#     julia --project=<TraitWorld> n122_member_queue_ends.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const IMPL = normpath(joinpath(@__DIR__, ".."))
include(joinpath(IMPL, "w194", "guard.jl"))
const PROJ = dirname(Base.active_project())
fails = String[]
lines_of(out) = split(out, '\n')
has(out, s) = any(l -> startswith(l, s), lines_of(out))
answered(out, T) = any(l -> startswith(l, "answer: $T "), lines_of(out))
function runcase(args::Vector{String}, what; seconds = 120)
    status, peak, dt, out = guarded(`$J --startup-file=no -t 2 --project=$PROJ $args`; rss_mb = 3000, seconds)
    println(rpad(what, 12), status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB")
    status === :ok || push!(fails, "$what: $status after $(round(dt, digits = 1)) s, peak $peak MB")
    return status, out
end
nest(n) = n == 0 ? "Int64" : "GW{" * nest(n - 1) * "}"     # as `print` shows a type of Main

# open issue 305's case
st, out = runcase([joinpath(IMPL, "w194", "pattern", "p_member.jl")], "p_member")
st === :ok && (has(out, "use(GW(1)) = 2 ") || push!(fails, "p_member: no `use(GW(1)) = 2`"))

# the probes, by the case runner
case(c) = runcase([joinpath(IMPL, "m305", "run_case.jl"), c], c)
for (c, within, past) in (("direct", [nest(1), nest(2)], [nest(3)]),
                          ("mutual", ["GW{Int64}", "HW{GW{Int64}}", "GW{HW{GW{Int64}}}"], ["HW{GW{HW{GW{Int64}}}}"]))
    local st, out = case(c)
    st === :ok || continue
    has(out, "value: 2") || push!(fails, "$c: no `value: 2`")
    for T in within; answered(out, T) || push!(fails, "$c: no answer for $T, within the bound"); end
    for T in past; answered(out, T) && push!(fails, "$c: an answer for $T, past the bound"); end
end
st, out = case("used")
if st === :ok
    has(out, "value: 8") || push!(fails, "used: no `value: 8`")
    for k in 1:9; answered(out, nest(k)) || push!(fails, "used: no answer for $(nest(k)), which the run reaches"); end
end
st, out = case("fault")
if st === :ok
    has(out, "run of 4 levels: 4") || push!(fails, "fault: the run of 4 levels did not return 4")
    any(l -> startswith(l, "raised: ") && occursin("ImplementError", l) && occursin(nest(6), l),
        lines_of(out)) || push!(fails, "fault: the run that reaches $(nest(6)) did not raise its ImplementError")
end

# the call left past the bound, reached at run time: `gnext` inlined into a caller compiled after the checks, with the
# call at GW^3 left (`../m305/cases/inl_fault2.jl`, the review of stage m305, F2). Dispatch checks GW^3 at its first use
# there and raises its fault; the root's run before returns 2
st, out = runcase([joinpath(IMPL, "m305", "run_case.jl"), "inl_fault2"], "inl_fault2")
if st === :ok
    has(out, "run of the root: 2") || push!(fails, "inl_fault2: the root's run did not return 2")
    any(l -> startswith(l, "raised: ") && occursin("ImplementError", l) && occursin(nest(3), l), lines_of(out)) ||
        push!(fails, "inl_fault2: the run that reaches $(nest(3)) through the call left did not raise its ImplementError")
end

# the closed build's rounds
st, out = runcase([joinpath(IMPL, "w194", "pattern", "p_rounds.jl")], "p_rounds"; seconds = 300)
st === :ok && (has(out, "p_rounds: done") || push!(fails, "p_rounds: no `p_rounds: done`"))

isempty(fails) || error("n122_member_queue_ends: " * join(fails, "; "))
println("n122_member_queue_ends: OK")
