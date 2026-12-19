# Gate (W-192 FT-A3, the Opus review of (b), F4; compiler §3.4, §2.7; the record's rule 11): the record a check writes
# does not depend on the order of the check's entries. The marking that decides whether a call is read at its constant's
# frame (`CRF_INLINE`, `CRF_BOTH`) is written during the check, where "a target with no code yet" depends on what was
# inferred first: a match inference did not reach that another entry reached, or a member of a recursion cycle not yet
# finished. Two cases, each checked with its entries in two orders, every record present in both compared by frame and
# statement: the marking of each row, and the record's answer (`record_answer`: what lies in its code and below).
# - `Dict`'s writes, whose one target with no code is a match inference did not reach (E-599, the review's p599);
# - a recursion cycle whose members call each other with constants, as entries in either order (rule 11: a call into a
#   member of its frame's own cycle is read at its instance and has the cycle's answer below).
const CC = Base.Compiler

module G113
dict(n::Int) = (d = Dict{String,Int}(); for i in 1:n; d[string(i)] = i; end; d)
# a cycle: each member calls the other with a constant; the constant's frame settled (flag true), the instance not
function c1(n::Int, v::Vector{Any}, flag::Bool)
    n <= 0 && return 0
    x = flag ? 1 : (abs(v[1])::Int)
    return c2(n - 1, v, true) + x
end
function c2(n::Int, v::Vector{Any}, flag::Bool)
    n <= 0 && return 1
    y = flag ? 2 : (abs(v[1])::Int)
    return c1(n - 1, v, true) + y
end
# an entry outside the cycle that calls a member with a constant
outer(v::Vector{Any}) = c1(3, v, true)
end

inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)

# the records a check writes for its entries (with the constant frames its rows hold), read before its code is dropped
function check(mis)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    CC.closed_check(Any[mis...], world, nothing; keep)
    recs = Any[]; seen = IdSet{Any}(); work = Any[]
    for ci in keep.codes
        r = CC.call_record(ci); r === nothing || push!(work, r)
    end
    while !isempty(work)
        r = pop!(work); r in seen && continue; push!(seen, r); push!(recs, r)
        for row in r.rows
            row.frames === nothing || append!(work, row.frames)
        end
    end
    m = Dict{String,Any}()
    for r in recs
        k = string(r.mi, r.constframe ? " (const)" : "")
        v = sort!([(Int(row.pc), row.flags & (CC.CRF_INLINE | CC.CRF_BOTH)) for row in r.rows])
        # (a frame inferred more than once in a check, as constant frames are, keeps each reading: compared as a set)
        e = get!(m, k, Set{Any}())
        push!(e, (v, CC.record_answer(r)))
    end
    CC.closed_drop!(keep, world)
    return m
end
# the targets with no code in a check's records
function nocode(mis)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    CC.closed_check(Any[mis...], world, nothing; keep)
    out = Any[]
    for ci in keep.codes
        r = CC.call_record(ci)
        r === nothing && continue
        for row in r.rows, t in row.targets
            CC.target_record(t, r.owner, r.facts) === nothing || continue
            CC.target_effects(t, r.owner, r.facts) === nothing || continue
            mi = t isa Core.MethodMatch ? CC.specialize_method(t) : t isa Core.CodeInstance ? CC.get_ci_mi(t) : t
            mi isa Core.MethodInstance && !any(x -> x === mi, out) && push!(out, mi)
        end
    end
    CC.closed_drop!(keep, world)
    return out
end
function compare(what, m1, m2)
    common = intersect(keys(m1), keys(m2))
    @assert !isempty(common) "$what: records in both checks"
    differ = [k for k in common if m1[k] != m2[k]]
    for k in first(differ, 3)
        println("  differs: ", k)
        for (v, a) in m1[k]; (v, a) in m2[k] || println("     first order  answer ", a, " ", [x for x in v if x[2] != 0]); end
        for (v, a) in m2[k]; (v, a) in m1[k] || println("     second order answer ", a, " ", [x for x in v if x[2] != 0]); end
    end
    @assert isempty(differ) "$what: $(length(differ)) of $(length(common)) records differ between the orders, e.g. $(first(differ))"
    return length(common)
end

# (1) Dict's writes: its target with no code as an entry first, and last
d = inst(G113.dict, Int)
nc = nocode([d])
n1 = compare("Dict", check([d]), check([nc..., d]))
n2 = compare("Dict, the target last", check([d]), check([d, nc...]))

# (2) the cycle: its members as entries in either order, and through an entry outside it
T = (Int, Vector{Any}, Bool)
a, b, o = inst(G113.c1, T...), inst(G113.c2, T...), inst(G113.outer, Vector{Any})
m_ab, m_ba = check([a, b]), check([b, a])
n3 = compare("the cycle", m_ab, m_ba)
n4 = compare("the cycle through an outer entry", check([o, b]), check([b, o]))
# (the cycle's members share one answer, whatever the order: a call left to dispatch lies in each)
for m in (m_ab, m_ba), (k, e) in m
    (occursin("c1(", k) || occursin("c2(", k)) && !occursin("(const)", k) || continue
    @assert all(x -> x[2] & CC.CRB_DYNCALL != 0, e) "$k: the cycle's answer names the call left to dispatch"
end

println("n113_marking_order: OK ($n1, $n2, $n3, $n4 records compared)")
