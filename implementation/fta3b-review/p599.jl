# The review of FT-A3 (b), S3: is the marking the writer puts in a record (a call read at its constant's frame, at both,
# or at its instance) independent of what else the check inferred first? E-599 asks "settled below" after the check, of
# the records as they are then; the marking is decided at each record's writing, where a target with no code yet is
# "not known". Dict's check (E-599's case) has 17 records whose reach holds a target with no code (a match inference did
# not reach). The probe checks `dict` alone, finds those targets, then checks them as entries first, `dict` after, and
# compares the marking of the rows of `dict`'s records (by frame, statement and flags).
#     julia --startup-file=no p599.jl
const CC = Base.Compiler
say(xs...) = (println(xs...); flush(stdout))
say("# p599: julia ", Base.GIT_VERSION_INFO.commit_short, ", node ", gethostname())
dict(n::Int) = (d = Dict{String,Int}(); for i in 1:n; d[string(i)] = i; end; d)
inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)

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
    return recs, keep, world
end
key(r) = string(r.mi, r.constframe ? " (const)" : "")
function marking(recs)
    m = Dict{String,Vector{Tuple{Int,UInt16}}}()
    for r in recs
        v = get!(m, key(r), Tuple{Int,UInt16}[])
        for row in r.rows
            f = row.flags & (CC.CRF_INLINE | CC.CRF_BOTH)
            push!(v, (Int(row.pc), f))
        end
    end
    for v in values(m); sort!(v); end
    return m
end
# the targets with no code in a check's records
function nocode(recs)
    out = Any[]
    for r in recs, row in r.rows, t in row.targets
        tr = CC.target_record(t, r.owner, r.facts)
        tr === nothing || continue
        CC.target_effects(t, r.owner, r.facts) === nothing || continue
        mi = t isa Core.MethodMatch ? CC.specialize_method(t) : t isa Core.CodeInstance ? CC.get_ci_mi(t) : t
        mi isa Core.MethodInstance && !any(x -> x === mi, out) && push!(out, mi)
    end
    return out
end

recs1, keep1, w1 = check([inst(dict, Int)])
m1 = marking(recs1)
nc = nocode(recs1)
say("dict alone: records ", length(recs1), ", marked ", count(x -> x[2] & CC.CRF_INLINE != 0, reduce(vcat, collect(values(m1)))),
    ", both ", count(x -> x[2] & CC.CRF_BOTH != 0, reduce(vcat, collect(values(m1)))), "; targets with no code ", length(nc))
for mi in nc; say("  no code: ", mi); end
CC.closed_drop!(keep1, w1)

recs2, keep2, w2 = check([nc..., inst(dict, Int)])
m2 = marking(recs2)
say("the targets first, then dict: records ", length(recs2), "; targets with no code ", length(nocode(recs2)))
# dict's records: those in both checks, by frame
function compare(m1, m2)
    ndiff = 0; nboth = 0
    for (k, v1) in m1
        v2 = get(m2, k, nothing)
        v2 === nothing && continue
        nboth += 1
        if v1 != v2
            ndiff += 1
            say("  differs: ", k, "\n     alone ", setdiff(v1, v2), "\n     after ", setdiff(v2, v1))
        end
    end
    return nboth, ndiff
end
nboth, ndiff = compare(m1, m2)
say("records in both checks ", nboth, "; whose marking differs ", ndiff)
CC.closed_drop!(keep2, w2)
