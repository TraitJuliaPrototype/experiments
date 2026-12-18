# The Opus review of FT-A3 (e) and (a): probes on julia `fta3a` 61c6ba31b3 (wt/fta3a-julia), Base only.
#     julia -t1 --startup-file=no probes.jl
# P1 a plain session writes no record; a fully typed method's code does.
# P3 a kept program's check: its records' memory (owned objects) against the packing model and the compressed code.
# P7 rule 12 per call: a row marked to be inlined (CRF_INLINE), and whether the check's optimizer inlined it.
# P4 an error thrown mid-check: the register of the check in progress restored.
# P5 a check nested in a check (a generator run while the outer check infers): the register restored to the outer.
const CC = Base.Compiler
say(xs...) = (println(xs...); flush(stdout))
say("# probes: julia ", Base.GIT_VERSION_INFO.commit_short, ", node ", gethostname(), ", load ",
    strip(read("/proc/loadavg", String)), ", threads ", Threads.nthreads())

function all_cis()
    out = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m
        for mi in Base.specializations(m)
            isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                push!(out, ci)
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    return out
end
nrecords(cis) = count(ci -> CC.call_record(ci) !== nothing, cis)

# ---- P1 -------------------------------------------------------------------------------------------------------------
let cis = all_cis()
    say("P1 sysimage+start: code instances ", length(cis), ", with a record ", nrecords(cis))
end
w1(v) = sort(v; rev = true)
w2(n) = Dict(string(k) => k for k in 1:n)
w3(x) = sprint(show, x)
w4(v::Vector{Any}) = sum(abs, v)
w1(rand(10)); w2(5); w3((1, "a", 2.0)); w4(Any[1, -2.0, 3])
Base.return_types(w4, (Vector{Any},)); Core.Compiler.return_type(w3, Tuple{Tuple{Int,String,Float64}})
let cis = all_cis()
    rec = [ci for ci in cis if CC.call_record(ci) !== nothing]
    say("P1 after a plain workload: code instances ", length(cis), ", with a record ", length(rec),
        isempty(rec) ? "" : string(" e.g. ", CC.get_ci_mi(rec[1])))
end
eval(Base.pushmeta!(:(ftw(v::Vector{Any}) = abs(v[1])), :fully_typed_warn))
precompile(ftw, (Vector{Any},))
let cis = all_cis()
    rec = [ci for ci in cis if CC.call_record(ci) !== nothing]
    say("P1 after a fully typed method's precompile: with a record ", length(rec), ": ",
        join(unique(string(CC.get_ci_mi(c).def.name) for c in rec), ", "))
end

# ---- P3, P7 ---------------------------------------------------------------------------------------------------------
const EXCL = Union{Type, Core.TypeName, TypeVar, Core.CodeInstance, Core.MethodInstance, Method, Module, Symbol,
                   Core.MethodTable, Function, Core.TypeofVararg, CC.ClosedCheck}
mutable struct M7; a::Union{Int,Float64,String}; end
@inline pick1(k::Int, v::Vector{Any}) = k == 1 ? (v[2]::Float64) : Float64(v[1] + 1)
cp1(v::Vector{Any}) = pick1(1, v)
cp2(x::Float64) = ntuple(i -> x * i, 3)
set7!(m::M7, x::Int) = (m.a = x; nothing)
prog(v::Vector{Float64}) = (sort!(v); s = string(sum(v)); d = Dict{String,Int}(); d[s] = length(s);
                            join([s, "x"], ",") * string(d[s]))
prog2(v::Vector{Any}, m::M7) = (set7!(m, 1); cp1(v)[1] + sum(cp2(1.0)))
instance(f, T, world = Base.get_world_counter()) =
    CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, world))::Core.MethodMatch)

function rule12(ci::Core.CodeInstance, r)
    src = ci.inferred
    src isa Core.CodeInfo || return (0, 0, 0, 0)
    marked = 0; inlined = 0; kept = 0; gone = 0
    for row in r.rows
        (row.flags & CC.CRF_INLINE) != 0 || continue
        (row.flags & CC.CRF_NESTED) == 0 || continue
        marked += 1
        frame = nothing
        for t in row.targets
            t isa CC.CallRecord && t.constframe && (frame = t)
        end
        callee = frame === nothing ? nothing : frame.mi.def
        isin = false; isinv = false
        for i in 1:length(src.code)
            fr = CC.TrimVerifier.shadow_written_frames(src.debuginfo, i)
            (isempty(fr) || fr[1][2] != row.pc) && continue
            if length(fr) >= 2
                d = fr[2][1]; m = d isa Core.MethodInstance ? d.def : d isa Core.CodeInstance ? CC.get_ci_mi(d).def : d
                m === callee && (isin = true)
            else
                st = src.code[i]
                if Meta.isexpr(st, :invoke)
                    t = st.args[1]
                    mi = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t
                    (mi isa Core.MethodInstance && mi.def === callee) && (isinv = true)
                end
            end
        end
        isinv ? (kept += 1) : isin ? (inlined += 1) : (gone += 1)
    end
    return (marked, inlined, kept, gone)
end

function kept_check(f, T)
    world = Base.get_world_counter()
    mi = instance(f, T, world)
    keep = CC.ClosedCheck(nothing)
    t = @elapsed errors, _ = CC.closed_check(Any[mi], world, nothing; keep)
    recs = Any[]; cis = Core.CodeInstance[]
    for ci in keep.codes
        r = CC.call_record(ci)
        r === nothing && continue
        push!(recs, r); push!(cis, ci)
    end
    # the records owned: the rows, their vectors, argument types, origins, matches, constant frames' records
    frames = Any[]
    for r in recs, row in r.rows
        row.frames === nothing || append!(frames, row.frames)
    end
    nrows = 0; nargs = 0; ntargets = 0
    for r in Iterators.flatten((recs, frames)), row in r.rows
        nrows += 1; ntargets += length(row.targets)
        row.argtypes === nothing || (nargs += length(row.argtypes))
    end
    owned = Base.summarysize(recs; exclude = EXCL) - Base.summarysize(Any[])
    model = 16 * nrows + 8 * nargs + 4 * ntargets
    code = 0; ncode = 0
    for ci in cis
        src = ci.inferred
        src isa Core.CodeInfo || continue
        m = CC.get_ci_mi(ci).def
        m isa Method || continue
        code += sizeof(ccall(:jl_compress_ir, Ref{String}, (Any, Any), m, src)); ncode += 1
    end
    m12 = [0, 0, 0, 0]
    for (ci, r) in zip(cis, recs)
        m12 .+= collect(rule12(ci, r))
    end
    nboth = 0
    for r in recs, row in r.rows
        (row.flags & CC.CRF_BOTH) != 0 && (nboth += 1)
    end
    say("P3 ", nameof(f), T, ": check ", round(t; digits = 2), " s, ", length(errors), " faults; code instances ",
        length(keep.codes), ", records ", length(recs), " (+", length(unique(objectid, frames)), " constant frames' records held by rows); rows ",
        nrows, ", argument types ", nargs, ", targets ", ntargets)
    say("   bytes: the records' own objects ", owned, " (", round(owned / max(nrows, 1); digits = 1), " a row); the packing model ",
        model, "; their code compressed ", code, " (", ncode, " instances): records/code ", round(owned / max(code, 1); digits = 2),
        ", model/code ", round(model / max(code, 1); digits = 2))
    say("P7 ", nameof(f), ": rows marked to be inlined ", m12[1], ": inlined by the check's optimizer ", m12[2],
        ", an invoke of the callee left at the statement ", m12[3], ", neither (folded or not found) ", m12[4],
        "; rows read at both ", nboth)
    CC.closed_drop!(keep, world)
    return nothing
end
kept_check(prog, (Vector{Float64},))
kept_check(prog2, (Vector{Any}, M7))
kept_check(w3, (Tuple{Int,String,Float64},))

# ---- P4 -------------------------------------------------------------------------------------------------------------
let world = Base.get_world_counter(), mi = instance(w4, (Vector{Any},), world)
    keep = CC.ClosedCheck(nothing)
    keep.mode = CC.CompileMode(keep.mode; verify_world = UInt(1))   # the verifier's world: no verifier there, it throws
    before = (CC.CLOSED_ACTIVE[], CC.closed_joins())
    err = try CC.closed_check(Any[mi], world, nothing; keep); nothing catch e; e end
    after = (CC.CLOSED_ACTIVE[], CC.closed_joins())
    say("P4 an error mid-check: thrown ", typeof(err), "; register before ", before, ", after ", after,
        after[1] === nothing && !after[2] ? " (restored)" : " (NOT RESTORED)")
    CC.closed_drop!(keep, world)
end

# ---- P5 -------------------------------------------------------------------------------------------------------------
module Nest
const CC = Base.Compiler
const seen = Any[]
inner_target(v::Vector{Any}) = abs(v[1])
@generated function gen(x)
    a = CC.CLOSED_ACTIVE[]
    world = ccall(:jl_get_world_counter, UInt, ())
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(inner_target), Vector{Any}}, 1, world))::Core.MethodMatch)
    errs = try CC.closed_check(Any[mi], world, nothing)[1] catch e; e end
    push!(seen, (a isa CC.ClosedCheck, CC.CLOSED_ACTIVE[] === a, errs isa Vector ? length(errs) : errs))
    return :(x)
end
outer(v::Vector{Any}) = gen(1) + abs(v[1])
outer2(v::Vector{Any}) = 1 + abs(v[1])
end
let world = Base.get_world_counter()
    e1 = CC.closed_check(Any[instance(Nest.outer, (Vector{Any},), world)], world, nothing)[1]
    e2 = CC.closed_check(Any[instance(Nest.outer2, (Vector{Any},), world)], world, nothing)[1]
    say("P5 a check nested in a check (the generator's): ", Nest.seen,
        " (outer active in the generator, the register the outer's after the inner, the inner's faults); the outer's faults ",
        length(e1), " against ", length(e2), " without the nested check; register after ", CC.CLOSED_ACTIVE[])
end
say("# done")
