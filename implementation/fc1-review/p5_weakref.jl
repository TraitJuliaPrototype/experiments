# fc1-review p5 (E-613), from fc1/debug/weakref.jl (E-608, B6), which counts only the cleared bits: Base's `==(::T, ::WeakRef)` and the `hash` instances whose
# `nodyncall` the corpus' session code clears while no row of their record explains it. After the comparison set's
# session programs (the must-refuse corpus' rows, as faults.jl runs them), every code instance (Julia's owner, valid now)
# of `==`, `isequal` or `hash` at a `WeakRef`: its bits; with `JULIA_RECORD_SESSION` (a session records every frame) its
# record's answer and what its cycle shares; the calls its own optimized code leaves on a path that returns; and the bits
# of each code instance its edges name. Each cleared bit is attributed: its own code, a callee's bit, or its recursion
# cycle (no call of its own and no callee outside the cycle with the bit cleared).
#     JULIA_RECORD_SESSION=1 julia -t1 --startup-file=no --project=<TraitWorld> weakref.jl
using TraitWorld, Test
const CC = Base.Compiler
const CORPUS = joinpath(@__DIR__, "..", "must-refuse", "rows")
say(xs...) = (println(xs...); flush(stdout))
say("# weakref: julia ", Base.GIT_VERSION_INFO.commit_short, ", node ", gethostname(), ", JULIA_RECORD_SESSION ",
    get(ENV, "JULIA_RECORD_SESSION", "-"))
function run_row(r)
    src = replace(r.package, "@enforce_fully_typed" => "@warn_not_fully_typed")
    try Test.collect_test_logs(() -> include_string(Main, src)) catch end
    haskey(r, :program) || return
    Test.collect_test_logs(() -> include_string(Main, r.program))
    pname = Symbol(match(r"module\s+(\w+)", r.program).captures[1])
    P = Base.invokelatest(getglobal, Main, pname)
    mainf = Base.invokelatest(getglobal, P, :main)
    Base.invokelatest(precompile, mainf, (Vector{String},))
    try Base.invokelatest(fully_typed, mainf, (Vector{String},)) catch end
end
ids = split(read(joinpath(@__DIR__, "..", "fta3-review", "logs", "all-row-ids.txt"), String))
rows = Dict{String,Any}()
for f in sort(readdir(CORPUS))
    endswith(f, ".jl") || continue
    r = Base.include(Module(), joinpath(CORPUS, f)); rows[r.id] = r
end
for id in ids
    try run_row(rows[String(id)]) catch e; say("row ", id, " failed: ", first(sprint(showerror, e), 200)) end
end

bits(ci::Core.CodeInstance) = (e = CC.decode_effects(ci.ipo_purity_bits); (CC.is_nortsite(e), CC.is_nodyncall(e)))
function valid_codes(mi)
    out = Core.CodeInstance[]
    isdefined(mi, :cache) || return out
    ci = mi.cache
    while true
        (ci.owner === nothing && ci.max_world == typemax(UInt)) && push!(out, ci)
        isdefined(ci, :next) || break
        ci = ci.next
    end
    return out
end
const DYNB = (Core._apply_iterate, Core.invoke, Core._call_latest, Core.invoke_in_world)
# the calls the code keeps on a path that returns, re-derived at its policy (the session keeps no trees of compiled code)
function own_calls(mi, ci)
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts = CC.ci_policy_facts(ci))
    ir, _ = try CC.typeinf_ircode(interp, mi, nothing) catch err; (err, nothing) end
    ir isa CC.IRCode || return ["(not re-derived)"]
    out = String[]
    for i in 1:length(ir.stmts)
        inst = ir.stmts[i]; st = inst[:stmt]
        Meta.isexpr(st, :call) || continue
        inst[:type] === Union{} && continue
        f = CC.singleton_type(CC.argextype(st.args[1], ir))
        (f isa Core.Builtin && !(f in DYNB)) && continue
        f === Core.throw_methoderror && continue
        push!(out, string(st))
    end
    return out
end
# the record's answer without what its cycle shares: its own rows, and below its calls outside the cycle
function own_answer(rec)
    a = 0x00
    for row in rec.rows
        row.flags & CC.CRF_NESTED == 0 || continue
        k = row.kind
        returns = row.flags & CC.CRF_RETURNS != 0 && row.flags & CC.CRF_RAISES == 0
        k === CC.CR_RTSITE && (a |= CC.CRB_RTSITE)
        (returns && (k === CC.CR_RTSITE || k === CC.CR_DYNAMIC)) && (a |= CC.CRB_DYNCALL)
        if CC.cr_settled(k) && k !== CC.CR_BUILTIN && k !== CC.CR_CONSTANT && row.flags & CC.CRF_CYCLE == 0
            a |= row.below & CC.CRB_RTSITE
            returns && (a |= row.below & CC.CRB_DYNCALL)
        end
    end
    return a
end
isweak(mi) = (m = mi.def; m isa Method && (m.name === :(==) || m.name === :isequal || m.name === :hash) &&
              any(p -> p === WeakRef, Base.unwrap_unionall(mi.specTypes).parameters))
counts = Dict{String,Int}()
for m in Iterators.flatten((methods(==), methods(isequal), methods(hash)))
    for mi in Base.specializations(m)
        mi isa Core.MethodInstance && isweak(mi) || continue
        for ci in valid_codes(mi)
            rt, dyn = bits(ci)
            counts["instances"] = get(counts, "instances", 0) + 1
            if dyn
                # (the review: an instance whose bit is set, its own optimized code's calls on any path and the bits of
                # each code instance its edges name: a set bit with a call kept, or a callee cleared, is a hole)
                calls = own_calls(mi, ci)
                cb = String[]
                for e in ci.edges
                    e isa Core.CodeInstance || continue
                    ee = CC.decode_effects(e.ipo_purity_bits)
                    CC.is_nodyncall(ee) || push!(cb, string(CC.get_ci_mi(e)))
                end
                k = isempty(calls) && isempty(cb) ? "bit set: no call kept, no callee cleared" : "bit set: a call kept or a callee cleared (inspect)"
                counts[k] = get(counts, k, 0) + 1
                say(mi, " | policy facts ", CC.ci_policy_facts(ci), " | ", k, " | calls ", calls, " | cleared callees ", cb)
                continue
            end
            counts["nodyncall cleared"] = get(counts, "nodyncall cleared", 0) + 1
            rec = CC.call_record(ci)
            why = if rec === nothing
                calls = own_calls(mi, ci)
                isempty(calls) ? "no record, no call in its code (unexplained)" : "no record (image code): a call its code keeps"
            elseif own_answer(rec) & CC.CRB_DYNCALL != 0
                "its record: a row, or below a call outside its cycle"
            elseif rec.cycle & CC.CRB_DYNCALL != 0
                "its record: the answer its recursion cycle shares (rule 11)"
            else
                "its record names none (unexplained)"
            end
            counts[why] = get(counts, why, 0) + 1
            rows = rec === nothing ? own_calls(mi, ci) :
                   [string(x.pc, ":", x.kind, "/", string(x.flags; base = 16), "/", x.below) for x in rec.rows if x.flags & CC.CRF_NESTED == 0]
            say(mi, " | policy facts ", CC.ci_policy_facts(ci), " | ", why, " | ", rec === nothing ? "" : string("cycle ", rec.cycle, " rows "), rows)
        end
    end
end
for (k, v) in sort!(collect(counts))
    say("# ", k, ": ", v)
end
