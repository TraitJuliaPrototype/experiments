# ne7 dbg (finding 345): which call infers the frames the bounds engine's pass reaches by no edge. In this process only,
# the engine's `note_frame!` also keeps, for each frame, the frame that asked for it (Julia's call stack of inference) and
# the statement it was at, and the chain of the check's and the compiler's functions on Julia's own stack; `trace` reports
# only the frames read past both walks, with that record. The engine's source is not changed.
#     julia --project=env dbg/f345.jl          (ODECore, one check)
using TraitWorld
const B = TraitWorld.Bounds
const CC = Base.Compiler
const PARENT = IdDict{Any,Any}()
const SEEN = Dict{Any,Int}()
const DETAIL = Ref(0)
function chain()
    out = String[]
    for fr in stacktrace()
        m = fr.linfo isa Core.MethodInstance ? fr.linfo.def : nothing
        m isa Method || continue
        (m.module === B || m.module === CC || parentmodule(m.module) === CC) || continue
        s = string(m.module === B ? "B." : "CC.", m.name)
        (isempty(out) || out[end] != s) && push!(out, s)
        length(out) >= 14 && break
    end
    return join(out, " < ")
end
@eval B function note_frame!(me::CC.InferenceState, st::State)
    mi = CC.frame_instance(me)
    if !haskey(Main.PARENT, mi)
        p = CC.frame_parent(me)
        Main.PARENT[mi] = (p, p isa CC.InferenceState ? p.currpc : 0, Main.chain())
    end
    any(x -> x === mi, st.pass) || push!(st.pass, mi)
    extra = nothing
    for info in me.stmt_info
        if info isa CC.FinalizerInfo
            extra === nothing && (extra = Any[])
            CC.add_edges!(extra, info.info)
        elseif info isa CC.SplitCallInfo
            CC.add_edges!(st.cands, info.info)
        end
    end
    extra === nothing || (st.tabs.reads[mi] = extra)
    return nothing
end
@eval B function trace(kind::Symbol, @nospecialize(x))
    kind === :unreached || return nothing
    Main.unreached(x)
end
function unreached(x)
    mi = x[1]
    p, pc, ch = get(PARENT, mi, (nothing, 0, "?"))
    if p isa CC.InferenceState
        pm = CC.frame_instance(p)
        stmt = pc > 0 ? p.src.code[pc] : nothing
        info = pc > 0 ? p.stmt_info[pc] : nothing
        key = (string(pm.def isa Method ? pm.def.name : pm), first(string(stmt), 120), string(typeof(info)), ch)
    else
        key = ("no parent frame", "", "", ch)
    end
    SEEN[key] = get(SEEN, key, 0) + 1
    if DETAIL[] < 12
        DETAIL[] += 1
        println("[unreached] ", first(string(mi.specTypes), 200), " (", x[2], ", ", x[3], ")")
        println("    asked by: ", key[1], " at ", key[2], "; its information ", key[3])
        p isa CC.InferenceState && println("    the asking frame: ", first(string(CC.frame_instance(p).specTypes), 200))
        println("    stack: ", ch)
    end
    return nothing
end
ENV["FTA2_TRACE"] = "1"
@eval using ODECore
M = getglobal(Main, :ODECore)
B.reset!()
r = Base.invokelatest(check_bounds, M)
println("ODECore: ", length(r.verdicts), " entries; frames read past both walks: ", B.UNREACHED[])
println("=== by the asking frame, its statement, the statement's information, the stack")
for (k, n) in sort(collect(SEEN); by = last, rev = true)
    println(lpad(n, 5), "  ", k[1], " | ", k[2], " | ", k[3], "\n       ", k[4])
end
exit(0)
