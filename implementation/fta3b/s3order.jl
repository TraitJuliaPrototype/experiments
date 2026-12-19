# FT-A3 (b), E-599: "settled below" and the order of the questions (the review of (a), S3). For the records of a few
# program checks (Base's code, rich in recursion cycles, as E-606's P3 and P7 chose it; the corpus' CP rows; a cycle of
# two records), each record's answer asked in two orders, forwards and backwards over the check's records, each order
# with one memo shared by its questions:
#   - by the order-dependent memo of step (a) (a record met again while deciding counted settled; every record decided
#     on the way kept its answer), re-implemented here;
#   - by the components' rule (`Compiler.settled_below`), where the build has it.
# And the marking the check wrote (rows read at a constant's frame, at both), which the rule decides.
#     julia --startup-file=no s3order.jl > logs/s3order-<label>.log
const CC = Base.Compiler
say(xs...) = (println(xs...); flush(stdout))
const NEW = isdefined(CC, :SettledBelow)
say("# E-599 s3order: julia ", Base.GIT_VERSION_INFO.commit_short, ", node ", gethostname(), ", load ",
    strip(read("/proc/loadavg", String)), "; the components' rule ", NEW ? "built" : "not built (step (a)'s memo)")

module S3
@noinline a(n::Int, v::Vector{Any}) = n <= 0 ? 0 : b(n - 1, v) + (abs(v[1])::Int)
@noinline b(n::Int, v::Vector{Any}) = n <= 0 ? 1 : a(n - 1, v)
@inline pick1(k::Int, v::Vector{Any}) = k == 1 ? (v[2]::Float64) : Float64(v[1] + 1)
cp1(v::Vector{Any}) = pick1(1, v)
cp2(x::Float64) = sum(ntuple(i -> x * i, 3))
mutable struct M4; a::Int; b::Union{Int,Nothing}; end
set4!(m::M4, x::Int) = (m.b = x; m)
sorts(v::Vector{Int}) = sort!(copy(v))
strs(x::Int, y::Float64) = string(x, " ", y)
dict(n::Int) = (d = Dict{String,Int}(); for i in 1:n; d[string(i)] = i; end; d)
joins(v::Vector{String}) = join(v, ", ")
shows(t::Tuple{Int,Float64,String}) = sprint(show, t)
end

function records(f, T)
    world = Base.get_world_counter()
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, world))::Core.MethodMatch)
    keep = CC.ClosedCheck(nothing)
    CC.closed_check(Any[mi], world, nothing; keep)
    out = Any[]; seen = IdSet{Any}(); work = Any[]
    for ci in keep.codes
        r = CC.call_record(ci)
        r === nothing || push!(work, r)
    end
    while !isempty(work)
        r = popfirst!(work)
        r in seen && continue
        push!(seen, r); push!(out, r)
        for row in r.rows
            row.frames === nothing || append!(work, row.frames)
        end
    end
    return out, keep, world
end

# step (a)'s memo, re-implemented (`settled_below` of julia fta3a 61c6ba31b3, its memo in a dictionary)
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
old_answers(rs) = (m = IdDict{Any,Int}(); Bool[old_settled(r, m) for r in rs])
new_answers(rs) = (sb = CC.SettledBelow(); UInt8[CC.settled_below(sb, r) for r in rs])

const TOT = zeros(Int, 9)
for (name, f, T) in (("cycle", S3.a, (Int, Vector{Any})), ("cp1", S3.cp1, (Vector{Any},)), ("cp2", S3.cp2, (Float64,)),
                     ("cp4", S3.set4!, (S3.M4, Int)), ("sort!", S3.sorts, (Vector{Int},)), ("string", S3.strs, (Int, Float64)),
                     ("Dict", S3.dict, (Int,)), ("join", S3.joins, (Vector{String},)), ("sprint(show)", S3.shows, (Tuple{Int,Float64,String},)))
    rs, keep, world = records(f, T)
    of = old_answers(rs); ob = reverse(old_answers(reverse(rs)))
    nold = count(of .!= ob)
    marked = 0; both = 0; rows = 0
    for r in rs, row in r.rows
        rows += 1
        (row.flags & CC.CRF_INLINE) != 0 && (marked += 1)
        (row.flags & CC.CRF_BOTH) != 0 && (both += 1)
    end
    line = string(rpad(name, 13), " records ", lpad(length(rs), 5), ", rows ", lpad(rows, 6), "; step (a)'s memo: settled ",
                  lpad(count(of), 5), " forwards, ", lpad(count(ob), 5), " backwards, ", lpad(nold, 3), " records differ")
    TOT[1] += length(rs); TOT[2] += nold; TOT[7] += marked; TOT[8] += both; TOT[9] += rows
    if NEW
        nf = new_answers(rs); nb = reverse(new_answers(reverse(rs)))
        nnew = count(nf .!= nb)
        settled = nf .== CC.SB_SETTLED
        # the components' rule against the memo (forwards): the memo settled, the rule not (a cycle's member, a target
        # with no code), and the converse
        a_not = count(of .& .!settled); not_a = count(.!of .& settled)
        line *= string("; the components' rule: settled ", lpad(count(settled), 5), ", not known ",
                       lpad(count(nf .== CC.SB_UNKNOWN), 3), ", ", lpad(nnew, 3), " differ by order; the memo settled",
                       " where the rule is not ", lpad(a_not, 4), ", the converse ", lpad(not_a, 3))
        TOT[3] += nnew; TOT[4] += a_not; TOT[5] += not_a; TOT[6] += count(nf .== CC.SB_UNKNOWN)
    end
    say(line, "; marked ", marked, ", both ", both)
    CC.closed_drop!(keep, world)
end
say("# total: records ", TOT[1], "; step (a)'s memo: ", TOT[2], " records whose answer depends on the order",
    NEW ? string("; the components' rule: ", TOT[3], " records whose answer depends on the order; the memo settled where the ",
                 "rule is not ", TOT[4], ", the converse ", TOT[5], "; not known ", TOT[6]) : "",
    "; rows ", TOT[9], ", marked to be inlined ", TOT[7], ", read at both ", TOT[8])
