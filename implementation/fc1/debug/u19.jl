# fc1, E-609 (the review of FT-A3's design, B5): rows U1 and U9's fully typed session code whose `nodyncall` is cleared
# while no row of its record names a call left to dispatch. For each such code instance: its bits, its record's rows
# (kind, flags, below, callee, targets and their bits), and the calls its optimized code leaves on a path that returns
# (as the optimizer's half of `nodyncall` reads them: a generic call, a dynamic builtin), each with its statement's info
# and the frame it was inlined from.
#     julia -t1 --startup-file=no --project=<TraitWorld> u19.jl
using TraitWorld, Test
const CC = Base.Compiler
const CORPUS = joinpath(@__DIR__, "..", "..", "must-refuse", "rows")
say(xs...) = (println(xs...); flush(stdout))
say("# u19: julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
    ", node ", gethostname())

function load_row(id)
    for f in sort(readdir(CORPUS))
        endswith(f, ".jl") || continue
        r = Base.include(Module(), joinpath(CORPUS, f))
        r.id == id && return r
    end
    error("no row $id")
end
function run_row(r)
    src = replace(r.package, "@enforce_fully_typed" => "@warn_not_fully_typed")
    try Test.collect_test_logs(() -> include_string(Main, src)) catch e; say("  package raised ", first(sprint(showerror, e), 200)) end
    haskey(r, :program) || return
    Test.collect_test_logs(() -> include_string(Main, r.program))
    pname = Symbol(match(r"module\s+(\w+)", r.program).captures[1])
    P = Base.invokelatest(getglobal, Main, pname)
    mainf = Base.invokelatest(getglobal, P, :main)
    Base.invokelatest(precompile, mainf, (Vector{String},))
    rep = try Base.invokelatest(fully_typed, mainf, (Vector{String},)) catch e; say("  fully_typed raised ", e); nothing end
    rep === nothing || say("  ", pname, ": fully typed ", Base.invokelatest(isfullytyped, rep), ", in a session ",
                           Base.invokelatest(isfullytyped, rep; session = true), ", session sites ",
                           [s.call for s in rep.session_sites])
    try say("  main returns ", Base.invokelatest(mainf, String[])) catch e; say("  main raised ", first(sprint(showerror, e), 300)) end
end

bits(e) = (rt = CC.is_nortsite(e), dyn = CC.is_nodyncall(e))
tname(t) = t isa Core.CodeInstance ? string("ci:", CC.get_ci_mi(t), " ", bits(CC.decode_effects(t.ipo_purity_bits))) :
           t isa CC.CallRecord ? string("frame:", t.mi) : t isa CC.FrameBits ? string("framebits:", t.mi, " ", bits(t.effects)) : string(typeof(t), ":", t)
val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a

function show_instance(ci)
    mi = CC.get_ci_mi(ci)
    e = CC.decode_effects(ci.ipo_purity_bits)
    say("== ", mi, " | policy facts ", CC.ci_policy_facts(ci), " | bits ", bits(e))
    rec = CC.call_record(ci)
    if rec !== nothing
        say("   record answer ", CC.record_answer(rec), " cycle ", rec.cycle)
        for row in rec.rows
            say("   row pc ", row.pc, " kind ", row.kind, " flags ", string(row.flags; base = 16), " below ", row.below,
                " callee ", row.callee, " argtypes ", row.argtypes, " targets ", [tname(t) for t in row.targets])
        end
    end
    # the optimized code at its policy, as the optimizer's half reads it
    tt = mi.specTypes
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts = CC.ci_policy_facts(ci))
    ir, rt = try only(Base.code_ircode_by_type(tt; interp)) catch err; say("   no IR: ", err); return end
    for i in 1:length(ir.stmts)
        inst = ir.stmts[i]
        st = inst[:stmt]
        (Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke) || Meta.isexpr(st, :foreigncall)) || continue
        f = Meta.isexpr(st, :call) ? CC.singleton_type(CC.argextype(st.args[1], ir)) : nothing
        dyn = Meta.isexpr(st, :call) && inst[:type] !== Union{} && !(f isa Core.Builtin && !(f in (Core._apply_iterate, Core.invoke, Core._call_latest, Core.invoke_in_world)))
        frames = try [string(x.def isa Core.MethodInstance ? x.def.def.name : x.def) for x in Base.IRShow.buildLineInfoNode(ir.debuginfo, nothing, i)] catch; String[] end
        say("   ", dyn ? "DYN " : "    ", i, ": ", st, " :: ", inst[:type], " | info ", typeof(inst[:info]),
            inst[:info] isa CC.MethodMatchInfo ? string(" ambig ", inst[:info].results.ambig, " matches ", length(inst[:info].results.matches), " fullmatch ", inst[:info].fullmatch) : "",
            " | from ", join(frames, " <- "))
    end
end

for id in ("U1", "U9")
    say("### row ", id)
    run_row(load_row(id))
end
# every fully typed session code instance of the rows' modules whose bit is cleared
for name in names(Main; all = true)
    startswith(string(name), "MR_") || continue
    M = getglobal(Main, name)
    M isa Module || continue
    for n in names(M; all = true)
        isdefined(M, n) || continue
        f = getglobal(M, n)
        f isa Function || continue
        for m in methods(f)
            m.module === M || continue
            for mi in Base.specializations(m)
                isdefined(mi, :cache) || continue
                ci = mi.cache
                while true
                    if ci.owner === nothing && ci.max_world == typemax(UInt)
                        e = CC.decode_effects(ci.ipo_purity_bits)
                        (CC.is_nodyncall(e) && CC.is_nortsite(e)) || show_instance(ci)
                    end
                    isdefined(ci, :next) || break
                    ci = ci.next
                end
            end
        end
    end
end
