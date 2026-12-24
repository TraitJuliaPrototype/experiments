# step1.jl: the two owners within a session, no image. The target program's check (E-972's session), what of it is kept and
# why the rest is not; a second program's check in the same session; each verdict against a check with nothing kept.
include(joinpath(@__DIR__, "session.jl"))
own(ci) = Float64(reinterpret(Float16, ci.time_infer_self))
function prepared(sig)                                     # the check the next question uses, with its notes on
    k = TW._take_program_check!(sig, Base.get_world_counter(), base)
    k.noted = Any[]
    TW._CHECKS_KEPT[base] = k; TW._PROGRAM_ENTRY[] = sig
    return k
end
function all_kept()                                        # every valid code instance under the kept owner
    out = Any[]; o = TW._kept_owner()
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                ci.owner === o && ci.max_world == typemax(UInt) && push!(out, ci)
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return out
end
# of code kept: whatever names a check, through its fields, its record and its typed code
function leaks(kept)
    bad = Any[]
    walk(x, d, seen, from, path = Any[]) = begin
        x isa CC.ClosedCheck && (push!(bad, (from, path)); return true)
        (d > 12 || x isa Union{Module,Method,Core.MethodInstance,Core.Binding,Type,Core.TypeName,Symbol,String,Function,Number}) && return false
        x in seen && return false
        ismutable(x) && push!(seen, x)
        if x isa Core.CodeInstance
            x.owner isa CC.ClosedCheck && (push!(bad, (from, Any[path; x])); return true)
            d > 0 && return false                          # (an edge: another of the kept, or the session's)
        end
        x isa AbstractArray && eltype(x) <: Union{Number,Bool} && return false
        if x isa Union{Array,Core.SimpleVector}
            for i in eachindex(x); isassigned(x, i) && walk(x[i], d + 1, seen, from, Any[path; i]) && return true; end
        else
            for i in 1:nfields(x); isdefined(x, i) && walk(getfield(x, i), d + 1, seen, from, Any[path; fieldname(typeof(x), i)]) && return true; end
        end
        return false
    end
    for ci in kept
        walk(ci, 0, IdSet{Any}(), CC.get_ci_mi(ci))
        s = isdefined(ci, :inferred) ? ci.inferred : nothing
        s isa String && walk(Base._uncompressed_ir(ci, s), 1, IdSet{Any}(), CC.get_ci_mi(ci))
    end
    return bad
end
function report(k, before)
    kept = filter(!in(before), all_kept()); mine = Any[c for c in k.codes if c.max_world == typemax(UInt)]
    tk, tm = sum(own, kept; init = 0.0), sum(own, mine; init = 0.0)
    println("  kept ", length(kept), " instances, ", round(tk; digits = 2), " s of inference; the check's own ", length(mine), ", ", round(tm; digits = 2), " s")
    whys = IdDict{Any,Set{Symbol}}()
    for (mi, w) in k.noted; push!(get!(() -> Set{Symbol}(), whys, mi), w); end
    n = Dict{Symbol,Int}(); firsts = Dict{Symbol,Vector{Any}}()        # (each may have several)
    for c in mine, x in get(whys, CC.get_ci_mi(c), (:rests_on_such_code,))
        n[x] = get(n, x, 0) + 1; push!(get!(() -> Any[], firsts, x), CC.get_ci_mi(c))
    end
    undecided = Any[]                                      # by their own record, the first of them
    for c in mine
        r = CC.call_record(c)
        r === nothing || haskey(whys, CC.get_ci_mi(c)) || !any(w -> w.flags & CC.CRF_UNDECIDED != 0 && w.flags & CC.CRF_CYCLE == 0, r.rows) || (push!(undecided, CC.get_ci_mi(c)); whys[CC.get_ci_mi(c)] = Set([:undecided]))
    end
    n[:undecided] = length(undecided)
    bad = leaks(kept); println("  kept code that names a check's: ", length(bad)); foreach(b -> println("    ", first(string(b), 400)), first(bad, 5))
    println("  why not: ", sort(collect(n); by = x -> -x[2]))
    bymod = Dict{Any,Vector{Float64}}()
    for c in mine
        m = CC.get_ci_mi(c).def.module; r = get!(() -> [0.0, 0.0], bymod, Base.moduleroot(m)); r[1] += 1; r[2] += own(c)
    end
    for (m, r) in first(sort(collect(bymod); by = x -> -x[2][2]), 8); println("    ", rpad(m, 28), Int(r[1]), "  ", round(1000r[2]; digits = 0), " ms"); end
    if get(ENV, "TAINT", "") != ""
        # each first reader: how much of the check's own code rests on it (its callers through the edges), and on it alone
        mis = IdDict{Any,Float64}(); callers = IdDict{Any,Vector{Any}}()
        for c in mine
            mi = CC.get_ci_mi(c); mis[mi] = get(mis, mi, 0.0) + own(c)
            for e in c.edges
                e isa Core.CodeInstance && (e = CC.get_ci_mi(e))
                e isa Core.MethodInstance && push!(get!(() -> Any[], callers, e), mi)
            end
        end
        roots = Any[mi for (mi, w) in whys if haskey(mis, mi) && !isempty(w)]
        up(r) = (s = Set{Any}([r]); w = Any[r]; while !isempty(w); for c in get(callers, pop!(w), ()); c in s || (push!(s, c); push!(w, c)); end; end; s)
        for sub in ([:members], [:members, :member, :member_open], [:members, :final_choice], [:members, :final_constant], [:members, :undecided])
            s = Set{Any}(); for (mi, w) in whys; haskey(mis, mi) && any(in(sub), w) && union!(s, up(mi)); end
            println("    own, were only ", sub, " the reasons: ", length(s), ", ", round(Int, 1000sum(x -> get(mis, x, 0.0), s; init = 0.0)), " ms")
        end
        ups = [r => up(r) for r in roots]
        n = IdDict{Any,Int}(); for (_, s) in ups, x in s; n[x] = get(n, x, 0) + 1; end
        rows = [(r, length(s), sum(x -> get(mis, x, 0.0), s), sum(x -> n[x] == 1 ? get(mis, x, 0.0) : 0.0, s)) for (r, s) in ups]
        for (r, a, t, alone) in sort(rows; by = x -> -x[3])
            println("    ", lpad(a, 5), lpad(round(Int, 1000t), 6), " ms, alone ", lpad(round(Int, 1000alone), 4), "  ", join(sort!(collect(whys[r])), ","), "  ", r.def.module, " ", first(string(r.specTypes), 170))
        end
    end
    if get(ENV, "NAMES", "") != ""
        for (x, ms) in firsts, mi in ms; println("    [", x, "] ", mi.def.module, " ", first(string(mi.specTypes), 200)); end
    end
end
verdicts = Dict{Any,String}()
seen = Set{Any}()
for (what, sig) in ("the target program" => M1, "a second program" => M2, "the target again" => M1)
    k = prepared(sig); empty!(k.noted)
    r, t = ask(sig)
    verdicts[what] = text(r)
    println(what, ": ", t, " ms, ", length(r.sites), " sites, ", length(r.refusals), " refusals"); report(k, seen)
    union!(seen, all_kept())
end
TW._KEEP_CHECKS[] = false
for (what, sig) in ("the target program" => M1, "a second program" => M2)
    TW._drop_kept_checks!()
    r, t = ask(sig)
    println(what, ", nothing kept: ", t, " ms; the same verdict: ", text(r) == verdicts[what])
    text(r) == verdicts[what] || (write("fresh.txt", text(r)); write("kept.txt", verdicts[what]))
end
println(verdicts["the target program"]); println(verdicts["a second program"])
