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
        v = sort!([(Int(row.pc), row.flags & (CC.CRF_INLINE | CC.CRF_BOTH), row.frames === nothing ? 0 : length(row.frames))
                   for row in r.rows])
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
# fc1-review p3 (E-613): what gate n113's tolerance excuses. For each record present in both orders whose marking or
# answer differs: at each statement whose marking differs, the number of constant frames in each order (inference made
# a frame in one order only: 0 against n; or n against m, both made); whether the record's answer differs too; and
# whether some row's `below` differs at a statement whose marking is the same (the gate compares no `below`).
#     julia p3_order.jl
println("# p3: julia ", Base.GIT_VERSION_INFO.commit_short)
function check2(mis)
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
        v = sort!([(Int(row.pc), row.flags & (CC.CRF_INLINE | CC.CRF_BOTH), row.frames === nothing ? 0 : length(row.frames), row.below,
                    row.flags & CC.CRF_UNDECIDED != 0) for row in r.rows])
        push!(get!(m, k, Set{Any}()), (v, CC.record_answer(r)))
    end
    CC.closed_drop!(keep, world)
    return m
end
function report(what, m1, m2)
    common = intersect(keys(m1), keys(m2))
    n = 0; zero_n = 0; n_m = 0; ansdiff = 0; belowonly = 0; multi = 0
    for k in common
        m1[k] == m2[k] && continue
        n += 1
        (length(m1[k]) == 1 && length(m2[k]) == 1) || (multi += 1; continue)
        (v1, a1), (v2, a2) = first(m1[k]), first(m2[k])
        length(v1) == length(v2) || continue
        a1 == a2 || (ansdiff += 1)
        marks = false
        for (x, y) in zip(v1, v2)
            if x[2] != y[2]
                marks = true
                (x[3] == 0 || y[3] == 0) ? (zero_n += 1) : (n_m += 1)
            elseif x[4] != y[4]
                belowonly += 1
                println("  ", what, ": below differs at the same marking: ", first(k, 140), " pc ", x[1], " below ", x[4], "/", y[4],
                        " undecided ", x[5], "/", y[5], " frames ", x[3], "/", y[3])
            end
        end
        if a1 != a2
            println("  ", what, ": answer differs ", a1, "/", a2, " (marking differs: ", marks, "): ", first(k, 140))
        end
    end
    println(what, ": records in both ", length(common), ", differing ", n, " (as sets of readings ", multi, "); statements whose marking differs with frames 0 against n: ",
            zero_n, ", n against m: ", n_m, "; records whose answer differs ", ansdiff, "; statements whose below differs at the same marking ", belowonly)
end
d = inst(G113.dict, Int)
nc = nocode([d])
report("Dict", check2([nc..., d]), check2([d, nc...]))
T = (Int, Vector{Any}, Bool)
a, b, o = inst(G113.c1, T...), inst(G113.c2, T...), inst(G113.outer, Vector{Any})
report("the cycle", check2([a, b]), check2([b, a]))
report("the cycle through an outer entry", check2([o, b]), check2([b, o]))
println("p3: done")
