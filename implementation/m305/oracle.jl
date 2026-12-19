# m305 (W-196, E-626): the oracle of a probe case. It reads the case's log (run_case.jl, under the guard) and compares
# what the rule of compiler §10.4 says with what the code did:
# - each traced decision on a member noted with no answer (`member note: t at X | by M at Y | compared with c | verdict`),
#   derived again here from the rule's text: a member noted inside no check is queued; else walk the chain of the
#   members queued so far (each with the member whose check noted it) from the noter up to the first member of t's
#   family at X whose own noter is of M's family at Y; none, queued; else compare t with M where M is of t's family at
#   X, else with that member, by inference's measure (`type_more_complex`, the two members as sources, inference's tuple
#   depth): more complex, left; else queued;
# - the case's expectations: the root call's value or the error it raises, the members that hold an answer and those
#   that do not, whether a use was left past the bound, and that every member the trace queued holds an answer.
#     julia --project=<TraitWorld> oracle.jl <case> <log> [<status>]
const CASE = ARGS[1]
const LOG = ARGS[2]
const STATUS = length(ARGS) >= 3 ? ARGS[3] : "ok"
include(joinpath(@__DIR__, "cases", "common.jl"))
include(joinpath(@__DIR__, "cases", CASE * ".jl"))
const CC = Base.Compiler
ev(s) = Core.eval(Main, Meta.parse(strip(s)))
family(T) = (u = Base.unwrap_unionall(T); u isa DataType ? u.name : T)
function rule_comparison(chain, t, X, noter)
    M, Y = noter
    a = noter
    for _ in 1:(length(chain) + 1)
        haskey(chain, a) || return nothing
        p = chain[a]
        if family(a[1]) === family(t) && a[2] === X && p !== nothing && family(p[1]) === family(M) && p[2] === Y
            return (family(M) === family(t) && Y === X) ? M : a[1]
        end
        p === nothing && return nothing
        a = p
    end
    return nothing
end
function rule_more_complex(t, c, M)
    sources = c === M ? Core.svec(Base.unwrap_unionall(c)) : Core.svec(Base.unwrap_unionall(c), Base.unwrap_unionall(M))
    return CC.type_more_complex(t, c, sources, 1, CC.InferenceParams().tuple_complexity_limit_depth, 0)
end
lines = readlines(LOG)
chain = Dict{Any,Any}()
ndec = nagree = nleft = 0
bad = String[]
queued = Any[]
for l in lines
    startswith(l, "member note: ") || continue
    parts = split(l[length("member note: ")+1:end], " | ")
    t_s, X_s = split(parts[1], " at "; limit = 2)
    t, X = ev(t_s), ev(X_s)
    by = parts[2][length("by ")+1:end]
    noter = by == "-" ? nothing : Tuple(ev.(split(by, " at "; limit = 2)))
    cs = parts[3][length("compared with ")+1:end]
    c = cs == "-" ? nothing : ev(cs)
    verdict = strip(parts[4])
    if noter === nothing
        ec, ev_ = nothing, "queued"
    else
        ec = rule_comparison(chain, t, X, noter)
        ev_ = ec === nothing ? "queued" : (rule_more_complex(t, ec, noter[1]) ? "left" : "queued")
    end
    global ndec += 1
    ok = ec == c && ev_ == verdict
    ok ? (global nagree += 1) : push!(bad, "$t at $X by $noter: the rule compares with $ec, $ev_; the code with $c, $verdict")
    verdict == "left" && (global nleft += 1)
    if verdict == "queued"
        haskey(chain, (t, X)) && push!(bad, "$t at $X queued twice")
        chain[(t, X)] = noter
        push!(queued, t)
    end
end
ans = Dict{Any,Symbol}()
for l in lines
    startswith(l, "answer: ") || continue
    s = l[length("answer: ")+1:end]
    i = findlast(' ', s)
    ans[ev(s[1:i-1])] = Symbol(s[i+1:end])
end
value = (i = findfirst(l -> startswith(l, "value: "), lines)) === nothing ? nothing : strip(lines[i][length("value: ")+1:end])
raised = (i = findfirst(l -> startswith(l, "raised: "), lines)) === nothing ? nothing : lines[i]
report = (i = findlast(l -> startswith(l, "member checks: "), lines)) === nothing ? "no report" : lines[i]
E = EXPECT
fails = String[]
STATUS == "ok" || push!(fails, "the case did not end: $STATUS")
if haskey(E, :raises)
    (raised !== nothing && occursin(string(E.raises), raised)) || push!(fails, "expected an error naming $(E.raises), got $(something(raised, "none"))")
    any(l -> startswith(l, "run of ") && endswith(l, ": $(E.value)"), lines) ||
        push!(fails, "expected the first run's value $(E.value)")
else
    value == string(E.value) || push!(fails, "expected the value $(E.value), got $(something(value, something(raised, "none")))")
end
for T in E.checked
    haskey(ans, T) || push!(fails, "no answer for $T, which the rule checks")
end
for T in E.unchecked
    haskey(ans, T) && push!(fails, "an answer for $T, which the rule leaves")
end
# a member's answer fails only where its own check finds a fault: a use left past the bound is typed as inferred, so
# the check of the member that noted it holds (a failure there would be the bound's)
for (T, a) in ans
    a === :failed && !(haskey(E, :raises) && T == E.raises) && push!(fails, "$T failed its check")
end
E.left === true && nleft == 0 && push!(fails, "no use left past the bound")
E.left === false && nleft > 0 && push!(fails, "$nleft uses left past the bound, none expected")
for T in queued
    haskey(ans, T) || push!(fails, "queued but no answer: $T")
end
append!(fails, bad)
println("oracle $CASE: decisions $ndec, the rule agrees on $nagree, left $nleft; answers $(length(ans)) ",
        "($(count(==(:passed), values(ans))) passed, $(count(==(:failed), values(ans))) failed); ",
        something(value === nothing ? nothing : "value $value", something(raised, "no value")), "; ", report)
println(isempty(fails) ? "AGREE $CASE" : "DISAGREE $CASE: " * join(fails, "; "))
