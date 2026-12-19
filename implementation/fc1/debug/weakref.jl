# fc1, E-608 (the review of FT-A3's design, B6): Base's `==(::T, ::WeakRef)` and the `hash` instances whose
# `nodyncall` the corpus' session code clears while no row of their record explains it. After the comparison set's
# session programs (the must-refuse corpus' rows, as faults.jl runs them), every code instance (Julia's owner, valid now)
# of `==`, `isequal` or `hash` at a `WeakRef`: its bits; with `JULIA_RECORD_SESSION` (a session records every frame) its
# record's answer and what its cycle shares; the calls its own optimized code leaves on a path that returns; and the bits
# of each code instance its edges name. Each cleared bit is attributed: its own code, a callee's bit, or its recursion
# cycle (no call of its own and no callee outside the cycle with the bit cleared).
#     JULIA_RECORD_SESSION=1 julia -t1 --startup-file=no --project=<TraitWorld> weakref.jl
using TraitWorld, Test
const CC = Base.Compiler
const CORPUS = joinpath(@__DIR__, "..", "..", "must-refuse", "rows")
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
ids = split(read(joinpath(@__DIR__, "..", "..", "fta3-review", "logs", "all-row-ids.txt"), String))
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
# the calls the optimized code keeps (a generic call, a dynamic builtin; as the optimizer's half reads them)
function own_calls(ci)
    src = try Base._uncompressed_ir(ci, ci.inferred) catch; nothing end
    src isa Core.CodeInfo || return ["(no code)"]
    out = String[]
    for (i, st) in enumerate(src.code)
        Meta.isexpr(st, :call) || continue
        src.ssavaluetypes isa Vector && src.ssavaluetypes[i] === Union{} && continue
        f = try CC.singleton_type(CC.argextype(st.args[1], src, CC.VarState[])) catch; nothing end
        (f isa Core.Builtin && !(f in DYNB)) && continue
        f === Core.throw_methoderror && continue
        push!(out, string(st))
    end
    return out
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
            dyn && continue
            counts["nodyncall cleared"] = get(counts, "nodyncall cleared", 0) + 1
            rec = CC.call_record(ci)
            calls = own_calls(ci)
            callees = String[]
            cleared_callee = false
            for e in ci.edges
                e isa Core.CodeInstance || continue
                b = bits(e)
                b[2] || (cleared_callee = true; push!(callees, string(CC.get_ci_mi(e))))
            end
            ans = rec === nothing ? "-" : string("record answer ", CC.record_answer(rec), " cycle ", rec.cycle)
            why = !isempty(calls) ? "its own code" : cleared_callee ? "a callee's bit" : "its recursion cycle"
            counts[why] = get(counts, why, 0) + 1
            rec === nothing || (counts[string("record explains: ", CC.record_answer(rec) & CC.CRB_DYNCALL != 0)] =
                                get(counts, string("record explains: ", CC.record_answer(rec) & CC.CRB_DYNCALL != 0), 0) + 1)
            say(mi, " | policy facts ", CC.ci_policy_facts(ci), " | ", why, " | ", ans, " | own calls ", calls,
                " | callees with the bit cleared ", callees)
        end
    end
end
for (k, v) in sort!(collect(counts))
    say("# ", k, ": ", v)
end
