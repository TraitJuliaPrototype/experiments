# Gate (W-192 FT-A3, S3; compiler §2.7, §3.4): "settled below" of a record, which decides whether a call into which
# constants propagated is read at its constant's frame, is a function of the records and the code that exists, not of
# the order of the questions. It is decided per strongly connected component of the records' targets: every member of
# a cycle of calls gets one answer. A target with no code yet is not known, so not settled. The answer is kept in no
# record (an image keeps only what the record states).
const CC = Base.Compiler

module G109
# a cycle of two records, the first with a later call left to dispatch (`abs` at `Any`)
@noinline a109(n::Int, v::Vector{Any}) = n <= 0 ? 0 : b109(n - 1, v) + (abs(v[1])::Int)
@noinline b109(n::Int, v::Vector{Any}) = n <= 0 ? 1 : a109(n - 1, v)
never109(x::Int) = x + 1
end

# (1) no answer is kept in the record
@assert !hasfield(CC.CallRecord, :settled) "the record keeps no memo of settled below"
@assert isdefined(CC, :SettledBelow) && isdefined(CC, :FrameBits)

# the records a program's check makes, read before the check's code is dropped
function checked(f, T)
    world = Base.get_world_counter()
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, world))::Core.MethodMatch)
    keep = CC.ClosedCheck(nothing)
    CC.closed_check(Any[mi], world, nothing; keep)
    recs = Any[]
    for ci in keep.codes
        r = CC.call_record(ci)
        r === nothing || push!(recs, r)
    end
    return recs, keep, world
end
recs, keep, world = checked(G109.a109, (Int, Vector{Any}))
byname(n) = first(r for r in recs if r.mi.def.name === n && !r.constframe)
ra, rb = byname(:a109), byname(:b109)

# (2) the cycle shares one answer, asked from either member first
ans(order) = (sb = CC.SettledBelow(); Any[CC.settled_below(sb, r) for r in order])
x1 = ans(Any[ra, rb]); x2 = ans(Any[rb, ra])
@assert x1[1] == x2[2] && x1[2] == x2[1] "the same answers in either order: $x1, $(reverse(x2))"
@assert x1[1] == CC.SB_NOT && x1[2] == CC.SB_NOT "both members not settled: a109 has a call left to dispatch"

# (3) the answer the order-dependent memo gave, for comparison: asked from a109 first, b109 was "settled" (a record met
# again while deciding counted as settled, and every record decided on the way kept its answer)
function old_settled(rec, memo)
    s = get(memo, rec, -1)
    s == 1 && return true; s == 0 && return false; s == 2 && return true
    memo[rec] = 2
    ok = true
    for row in rec.rows
        row.flags & CC.CRF_NESTED == 0 || continue
        if !CC.cr_settled(row.kind); ok = false; break; end
        for t in row.targets
            r = CC.target_record(t, rec.owner, rec.facts)
            okt = r === nothing ? (e = CC.target_effects(t, rec.owner, rec.facts); e === nothing || CC.bits_settled(e)) :
                                  old_settled(r, memo)
            okt || (ok = false; break)
        end
        ok || break
    end
    memo[rec] = ok ? 1 : 0
    return ok
end
m = IdDict{Any,Int}(); old_settled(ra, m)
@assert m[rb] == 1 "the case discriminates: the order-dependent memo called b109 settled when asked from a109 first"
m = IdDict{Any,Int}(); @assert !old_settled(rb, m) "and not settled when asked from b109 first"

# (4) every record of the check: the same answers in whatever order the questions come
fwd = ans(recs); rev = reverse(ans(reverse(recs)))
@assert fwd == rev "every record's answer is the same forwards and backwards ($(count(fwd .!= rev)) differ)"
# with the check's own memo (kept per round, answers no target without code took part in) as well
sbk = CC.SettledBelow(IdDict{Any,UInt8}(), IdDict{Any,UInt8}())
@assert Any[CC.settled_below(sbk, r) for r in recs] == fwd

# (5) a target with no code yet is not known, so not settled (it was counted settled)
mi0 = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(G109.never109), Int}, 1, world))::Core.MethodMatch)
@assert CC.record_code_of(mi0, nothing, false) === nothing && CC.record_code_of(mi0, nothing, true) === nothing "never109 has no code"
row = CC.CallRow(Int32(1), CC.CR_FACT, 0x00, CC.CRF_RETURNS, Int32(0), Any[mi0], nothing, nothing, nothing, nothing, nothing)
syn = CC.CallRecord(ra.mi, nothing, false, false, CC.CallRow[row], nothing)
@assert CC.settled_below(CC.SettledBelow(), syn) == CC.SB_UNKNOWN "a target with no code is not known"
@assert !CC.target_settled(mi0, nothing, false) "and not settled"

CC.closed_drop!(keep, world)
println("n109_settled_below: OK")
