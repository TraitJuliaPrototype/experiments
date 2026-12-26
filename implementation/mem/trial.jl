# trial.jl: the rule of part 1 laid into the running compiler (as ../kept-review/fixplace.jl does; no build of Julia). MEM=base|union|pre|all|live, README §1.
# The evidence is read from a frame's typed code when inference has finished it, in SSA form, before inlining. It is a list of notes, held with the answer
# (the `InferenceResult`, or the code instance made of it), with the answers the frame's calls took. After a round the notes of every answer that the
# program's code reaches are applied. A note: (1, T, P) a type forgotten at a place, (2, S, P) a flow, (3, global, place) a read, (4, global, _) a store,
# (5, value, P) a constant at a place, (6, value, _) a constant the code holds.
let mode = QuoteNode(Symbol(get(ENV, "MEM", "base"))), names = get(ENV, "MEM_NAMES", "0") == "1", nm = get(ENV, "MEM_NM", "0") == "1", places = get(ENV, "MEM_PLACES", "0") == "1"
Core.eval(Core.Compiler, quote
    const MEM = $mode; const MEM_NAMES = $names; const MEM_NM = $nm      # (MEM_NM=1: "a split with no member was met" is asked of the last round, not of every round so far)
    const MEM_PLACES = $places      # (MEM_PLACES=1: also the places that no reading has today, README §3)
    mutable struct MemState
        buf::Union{Nothing,Vector{Any}}      # where the notes go while a frame is read; `nothing`: to the tables
        cur::Any                             # the answer whose code the optimizer has in hand
        frames::IdDict{Any,Any}              # an answer (`InferenceResult`, `CodeInstance`) => svec(notes, answers its calls took)
        bymi::IdDict{Any,Any}                # an instance => its general code's last frame
        all::Vector{Any}                     # every frame read since the check or build began
        first::IdDict{Any,Int}               # `live`: the fewest members each set was read with in this round
        infer::Bool
        round::Int; nframes::Int; nopt::Int; t0::UInt64; tread::UInt64; tapply::UInt64
        last::Vector{Any}                    # the last round's sets with their members
        missed::Vector{Any}; tstart::UInt64; ntotal::Int; trip::Vector{Any}; reached::Int
    end
    const MEMS = MemState(nothing, nothing, IdDict{Any,Any}(), IdDict{Any,Any}(), Any[], IdDict{Any,Int}(), true, 0, 0, 0, UInt64(0), UInt64(0), UInt64(0), Any[], Any[], UInt64(0), 0, Any[], 0)
end)
end
# the originals under another name
let dir = joinpath(ENV["MEM_TREE"], "Compiler", "src"), srcs = Dict{String,String}()
    global function mem_original(file, name)
        src = get!(() -> read(joinpath(dir, file), String), srcs, file)
        m = match(Regex("\\nfunction $name\\(.*?\\nend\\n", "s"), src)
        m === nothing && error("trial.jl: no $name in $file")
        Core.eval(Core.Compiler, Meta.parse(replace(m.match, "function $name(" => "function mem0_$name("; count = 1)))
    end
end
mem_original("abstractinterpretation.jl", "note_used_type!")
mem_original("abstractinterpretation.jl", "note_closed_flow!")
mem_original("abstractinterpretation.jl", "closed_site")
mem_original("abstractinterpretation.jl", "closed_candidates")
mem_original("abstractinterpretation.jl", "closed_candidates_grew")
mem_original("abstractinterpretation.jl", "closed_note_result!")
mem_original("abstractinterpretation.jl", "closed_note_runtime!")
mem_original("abstractinterpretation.jl", "closed_build_reinfer!")
mem_original("abstractinterpretation.jl", "closed_used_reset!")
mem_original("abstractinterpretation.jl", "closed_report_saturated")
mem_original("typeinfer.jl", "closed_note_used!")
mem_original("typeinfer.jl", "closed_note_constant!")
mem_original("optimize.jl", "optimize_passes")
mem_original("ssair/inlining.jl", "ssa_inlining_pass!")
Core.eval(Core.Compiler, quote
    # --- the notes go to a buffer while a frame is read
    function note_used_type!(@nospecialize(T), @nospecialize(P))
        b = MEMS.buf
        b === nothing && return mem0_note_used_type!(T, P)
        (P isa ClosedSite || !closed_keeps_type(P)) && push!(b, 1, T, P)
        return nothing
    end
    function note_closed_flow!(@nospecialize(S), @nospecialize(P))
        b = MEMS.buf
        b === nothing && return mem0_note_closed_flow!(S, P)
        # (a union's component that is a component of the place's union stays at it: a value of the one is no value of the other)
        if S isa Union && P isa Union
            for s in uniontypes(S); any(@nospecialize(p) -> p === s, uniontypes(P)) || note_closed_flow!(s, P); end
            return nothing
        end
        S isa Union || (P isa Union && any(@nospecialize(p) -> p === S, uniontypes(P)) && return nothing)
        push!(b, 2, S, P)
        return nothing
    end
    function closed_site(@nospecialize(key), k::Int, @nospecialize(T))
        s = mem0_closed_site(key, k, T)
        b = MEMS.buf
        b !== nothing && s isa ClosedSite && push!(b, 2, s, T)
        return s
    end
    function closed_note_constant!(@nospecialize(v), @nospecialize(P), depth::Int)
        b = MEMS.buf
        b === nothing && return mem0_closed_note_constant!(v, P, depth)
        push!(b, 5, v, P)
        return nothing
    end
    # --- a frame's code read
    mem_general(r::InferenceResult) = r.overridden_by_const === nothing
    struct MemConst; mi::MethodInstance; n::Int; end          # a constant's frame, as a place's key
    const MEM_KEYS = IdDict{InferenceResult,MemConst}()
    mem_key(r::InferenceResult) = mem_general(r) ? r.linfo : get!(() -> MemConst(r.linfo, length(MEM_KEYS)), MEM_KEYS, r)
    function mem_answer!(out::Vector{Any}, @nospecialize(obj), mi::MethodInstance)
        rt = Any; P = nothing
        if obj isa InferenceResult
            obj.result === nothing || (rt = widenconst(ignorelimited(obj.result)))
            mem_general(obj) || (P = mem_key(obj))
        elseif obj isa CodeInstance
            isdefined(obj, :rettype) && (rt = widenconst(obj.rettype))
        end
        push!(out, svec(obj, mi, rt, P))
        return nothing
    end
    function mem_const!(out::Vector{Any}, @nospecialize(res), @nospecialize(edge), @nospecialize(mi))
        if res isa ConstPropResult
            mem_answer!(out, res.result, res.result.linfo)
        elseif res isa VolatileInferenceResult
            mem_answer!(out, res.inf_result, res.inf_result.linfo)
        elseif res isa ConcreteResult && may_inline_concrete_result(res)
        elseif res isa Union{SemiConcreteResult,ConcreteResult}
            mem_answer!(out, res.edge, get_ci_mi(res.edge))
        elseif edge isa CodeInstance
            mem_answer!(out, edge, get_ci_mi(edge))
        elseif mi isa MethodInstance
            mem_answer!(out, mi, mi)
        end
        return nothing
    end
    function mem_matches!(out::Vector{Any}, info::MethodMatchInfo, results, base::Int)
        for i in 1:length(info.results)
            e = info.edges[i]
            mi = nothing
            if e === nothing
                m = info.results[i]
                mi = has_free_typevars(m.spec_types) ? nothing : specialize_method(m; preexisting = true)
            end
            mem_const!(out, results === nothing ? nothing : results[base + i], e, mi)
        end
        return base + length(info.results)
    end
    # the answers a call took: svec(answer, instance, result type, the answer itself where it is a constant's frame)
    function mem_answers!(out::Vector{Any}, @nospecialize(info))
        if info isa MethodMatchInfo
            mem_matches!(out, info, nothing, 0)
        elseif info isa UnionSplitInfo
            for s in info.split; mem_matches!(out, s, nothing, 0); end
        elseif info isa ConstCallInfo
            c = info.call
            if c isa MethodMatchInfo
                mem_matches!(out, c, info.results, 0)
            else
                n = 0
                for s in c.split; n = mem_matches!(out, s, info.results, n); end
            end
        elseif info isa SplitCallInfo || info isa MethodResultPure || info isa VirtualMethodMatchInfo || info isa FinalizerInfo || info isa ModifyOpInfo
            mem_answers!(out, info.info)
        elseif info isa ApplyCallInfo
            mem_answers!(out, info.call)
            for a in info.arginfo
                a === nothing || for c in a.each; mem_answers!(out, c.info); end
            end
        elseif info isa UnionSplitApplyCallInfo
            for x in info.infos; mem_answers!(out, x); end
        elseif info isa InvokeCallInfo
            mem_const!(out, info.result, info.edge, nothing)
        elseif info isa InvokeCICallInfo
            mem_answer!(out, info.edge, get_ci_mi(info.edge))
        elseif info isa OpaqueClosureCallInfo
            mem_const!(out, info.result, info.edge, nothing)
        elseif info isa OpaqueClosureCreateInfo
            mem_answers!(out, info.unspec.info)
        end
        return out
    end
    mem_type(@nospecialize(x), ir::IRCode) = widenconst(ignorelimited(argextype(x, ir)))
    function mem_field(@nospecialize(O), @nospecialize(nm), @nospecialize(T))
        U = unwrap_unionall(O)
        i = (U isa DataType && isstructtype(U) && !(U <: Tuple) && nm isa Const) ?
            (nm.val isa Symbol ? fieldindex(U, nm.val, false) : nm.val isa Int ? nm.val : 0) : 0
        nf = U isa DataType ? datatype_fieldcount(U) : nothing
        (nf === nothing || !(1 <= i <= nf)) && return T
        return isconcretetype(O) ? closed_field_site(O, i) : closed_site(U.name, i, T)
    end
    function mem_global(@nospecialize(M), @nospecialize(s))
        (M isa Const && M.val isa Module && s isa Const && s.val isa Symbol) || return nothing
        bp = closed_global_place(M.val::Module, s.val::Symbol)
        bp === nothing && return nothing
        push!(MEMS.buf::Vector{Any}, 3, bp.first, bp.second)
        return bp.second
    end
    # the places a value comes from (as `closed_origins!`, but in the code as inferred: a call has its callees' results, each answer's own)
    function mem_origins!(out::Vector{Any}, @nospecialize(x), ir::IRCode, r::InferenceResult, visited::BitSet)
        if x isa Argument
            T = mem_type(x, ir)
            m = r.linfo.def
            site = m isa Method && x.n >= 1 && !(m.isva && x.n >= Int(m.nargs))
            push!(out, site ? closed_site(mem_key(r), x.n, T) : T)
        elseif x isa SSAValue
            x.id in visited && return out
            push!(visited, x.id)
            stmt = ir[x][:stmt]; T = mem_type(x, ir)
            if stmt isa PhiNode
                for k = 1:length(stmt.values); isassigned(stmt.values, k) && mem_origins!(out, stmt.values[k], ir, r, visited); end
            elseif stmt isa PhiCNode
                for k = 1:length(stmt.values)
                    isassigned(stmt.values, k) || continue
                    u = stmt.values[k]; us = u isa SSAValue ? ir[u][:stmt] : nothing
                    us isa UpsilonNode && isdefined(us, :val) && mem_origins!(out, us.val, ir, r, visited)
                end
            elseif stmt isa PiNode
                mem_origins!(out, stmt.val, ir, r, visited)
            elseif isexpr(stmt, :call)
                info = ir[x][:info]
                f = singleton_type(argextype(stmt.args[1], ir))
                if f === getfield && length(stmt.args) >= 3
                    push!(out, mem_field(mem_type(stmt.args[2], ir), argextype(stmt.args[3], ir), T))
                elseif f === Core.memoryrefget && length(stmt.args) >= 2
                    R = mem_type(stmt.args[2], ir)
                    push!(out, R isa DataType && isconcretetype(R) && R <: GenericMemoryRef ? closed_site(R, 0, R.parameters[2]) : T)
                elseif f === getglobal && length(stmt.args) >= 3
                    g = mem_global(argextype(stmt.args[2], ir), argextype(stmt.args[3], ir))
                    push!(out, g === nothing ? T : g)
                elseif f === typeassert && length(stmt.args) >= 3 && closed_site_typed(T)
                    mem_origins!(out, stmt.args[2], ir, r, visited)
                elseif f === Core.ifelse && length(stmt.args) >= 4
                    mem_origins!(out, stmt.args[3], ir, r, visited); mem_origins!(out, stmt.args[4], ir, r, visited)
                elseif info isa SplitCallInfo && info.rt isa Type && closed_typed_by_set(info.rt)
                    push!(out, T)                       # (its branches' results are forgotten at the declared result, a set's place)
                else
                    as = mem_answers!(Any[], info)
                    isempty(as) && push!(out, T)
                    for a in as
                        a = a::SimpleVector
                        push!(out, closed_site(a[4] === nothing ? a[2] : a[4], 0, a[3]))
                        a[4] === nothing || push!(out, closed_site(a[2], 0, a[3]))
                    end
                end
            elseif stmt isa GlobalRef
                g = mem_global(Const(stmt.mod), Const(stmt.name)); push!(out, g === nothing ? T : g)
            else
                push!(out, T)
            end
        elseif x isa GlobalRef
            g = mem_global(Const(x.mod), Const(x.name)); push!(out, g === nothing ? mem_type(x, ir) : g)
        else
            push!(out, mem_type(x, ir))
        end
        return out
    end
    function mem_value!(@nospecialize(x), @nospecialize(P), ir::IRCode, r::InferenceResult)
        (P isa ClosedSite || (P isa Type && !closed_keeps_type(P))) || return nothing
        t = argextype(x, ir)
        t isa Const && return closed_note_constant!(t.val, P, 0)
        t = widenconst(ignorelimited(t))
        t isa Type || return nothing
        note_used_type!(t, P)
        MEM_PLACES && mem_tuple!(t, P)
        closed_keeps_type(t) && return nothing
        for o in mem_origins!(Any[], x, ir, r, BitSet())
            o isa DataType && isconcretetype(o) ? note_used_type!(o, P) : note_closed_flow!(o, P)
        end
        return nothing
    end
    # the arguments `args[from]` (the callee) and on go to the places of the answer's parameters
    function mem_args!(args::Vector{Any}, from::Int, a::SimpleVector, ir::IRCode, r::InferenceResult)
        mi = a[2]::MethodInstance; spec = unwrap_unionall(mi.specTypes)
        (spec isa DataType && !isempty(spec.parameters)) || return nothing
        np = length(spec.parameters); m = mi.def
        for k in from:length(args)
            n = k - from + 1
            P = spec.parameters[min(n, np)]
            isvarargtype(P) && (P = unwrapva(P))
            closed_keeps_type(P) && continue
            sited = m isa Method && !(m.isva && n >= Int(m.nargs))
            mem_value!(args[k], sited ? closed_site(mi, n, P) : P, ir, r)
            sited && a[4] !== nothing && mem_value!(args[k], closed_site(a[4], n, P), ir, r)
        end
        return nothing
    end
    # `f(xs...)`: the elements of each container, by place while the lengths are known
    function mem_apply!(args::Vector{Any}, a::SimpleVector, ir::IRCode)
        mi = a[2]::MethodInstance; spec = unwrap_unionall(mi.specTypes)
        (spec isa DataType && !isempty(spec.parameters)) || return nothing
        np = length(spec.parameters); m = mi.def; n = 2; exact = true
        function note(@nospecialize(F), lo::Int, hi::Int)
            for q in lo:hi
                P = spec.parameters[min(q, np)]; isvarargtype(P) && (P = unwrapva(P))
                closed_keeps_type(P) && continue
                S = m isa Method && !(m.isva && q >= Int(m.nargs)) ? closed_site(mi, q, P) : P
                note_used_type!(F, S); note_closed_flow!(F, S)
            end
        end
        for k in 4:length(args)
            T = mem_type(args[k], ir)
            if T isa DataType && T <: Tuple
                for F in T.parameters
                    v = isvarargtype(F); v && (F = unwrapva(F); exact = false)
                    exact ? (note(F, n, n); n += 1) : note(F, n, np)
                end
            else
                exact = false
                E = T isa DataType && (T <: Array || T <: SimpleVector) ? (T <: SimpleVector ? Any : eltype(T)) : Any
                note(E, n, np)
            end
        end
        return nothing
    end
    function mem_raised!(@nospecialize(x), ir::IRCode, r::InferenceResult)
        closed_by_use(Exception) || return nothing
        return mem_value!(x, mem_type(x, ir) <: Exception ? Exception : closed_raised_site(), ir, r)
    end
    function mem_store!(M, s, v, ir::IRCode, r::InferenceResult)
        M = argextype(M, ir); s = argextype(s, ir)
        (M isa Const && M.val isa Module && s isa Const && s.val isa Symbol) || return nothing
        bp = closed_global_place(M.val::Module, s.val::Symbol)
        bp === nothing && return nothing
        push!(MEMS.buf::Vector{Any}, 4, bp.first, nothing)
        return mem_value!(v, bp.second, ir, r)
    end
    function mem_held!(@nospecialize(x), ir::IRCode)
        (x isa Argument || x isa SlotNumber || x isa Expr) && return nothing
        t = argextype(x, ir)
        t isa Const || return nothing
        v = t.val; T = typeof(v)
        (T isa DataType && !isbitstype(T) && !(v isa Type) && !(v isa Module) && !(v isa Symbol) && !(v isa String) && !(v isa Core.Builtin)) || return nothing
        push!(MEMS.buf::Vector{Any}, 6, v, nothing)
        return nothing
    end
    # MEM_PLACES. A global read whatever becomes of its value; what a function without arguments returns, as a task's result (the runtime stores it); a
    # tuple's elements at a place whose type is a tuple of wider ones; every object of a constant
    function mem_reads!(stmt, ir::IRCode)
        stmt isa GlobalRef && (mem_global(Const(stmt.mod), Const(stmt.name)); return nothing)
        stmt isa Expr || return nothing
        for x in stmt.args; x isa GlobalRef && mem_global(Const(x.mod), Const(x.name)); end
        isexpr(stmt, :call) && length(stmt.args) >= 3 && singleton_type(argextype(stmt.args[1], ir)) === getglobal &&
            mem_global(argextype(stmt.args[2], ir), argextype(stmt.args[3], ir))
        return nothing
    end
    function mem_task!(rt, r::InferenceResult)
        S = unwrap_unionall(r.linfo.specTypes)
        S isa DataType && length(S.parameters) == 1 || return nothing
        P = closed_field_site(Task, fieldindex(Task, :result, false))
        note_used_type!(rt, P); note_closed_flow!(closed_site(mem_key(r), 0, rt), P)
        return nothing
    end
    function mem_tuple!(@nospecialize(t), @nospecialize(P))
        Q = P isa ClosedSite ? closed_place_type(P) : P
        (t isa DataType && t <: Tuple && Q isa DataType && Q <: Tuple && length(t.parameters) == length(Q.parameters)) || return nothing
        for k in 1:length(t.parameters)
            a = t.parameters[k]; b = Q.parameters[k]
            (isvarargtype(a) || isvarargtype(b) || a === b) && continue
            note_used_type!(a, b); closed_keeps_type(a) || note_closed_flow!(a, b)
        end
        return nothing
    end
    const MEM_WALKED = Int[0]
    function mem_walk!(@nospecialize(v), @nospecialize(P), seen::IdSet{Any})
        work = Any[svec(v, P)]
        while !isempty(work)
            x = pop!(work)::SimpleVector; v = x[1]; P = x[2]; T = typeof(v)
            (P isa Type || P isa ClosedSite) && note_used_type!(T, P)
            T isa DataType || continue
            (isbitstype(T) || v isa Type || v isa Module || v isa Method || v isa MethodInstance || v isa CodeInstance || v isa Symbol || v isa String) && continue
            v in seen && continue
            push!(seen, v); MEM_WALKED[1] += 1
            if v isa Array || v isa GenericMemory
                E = eltype(v); closed_holds_none(E) && continue
                EP = closed_site(typeof(v isa Array ? getfield(v, :ref) : Core.memoryrefnew(v)), 0, E)
                for i = 1:length(v); isassigned(v, i) && push!(work, svec(v[i], EP)); end
            elseif isstructtype(T)
                for i = 1:fieldcount(T)
                    F = fieldtype(T, i); closed_holds_none(F) && continue
                    isdefined(v, i) && push!(work, svec(getfield(v, i), isconcretetype(T) ? closed_field_site(T, i) : F))
                end
            end
        end
        return nothing
    end
    function mem_read!(ir::IRCode, r::InferenceResult)
        buf = MEMS.buf = Any[]
        callees = Any[]
        rt = widenconst(ignorelimited(r.result))
        MEM_PLACES && mem_task!(rt, r)
        for i in 1:length(ir.stmts)
            stmt = ir[SSAValue(i)][:stmt]
            MEM_PLACES && mem_reads!(stmt, ir)
            stmt isa Expr && stmt.head !== :meta && for k in 1:length(stmt.args); mem_held!(stmt.args[k], ir); end
            if stmt isa ReturnNode
                isdefined(stmt, :val) && (mem_value!(stmt.val, closed_site(mem_key(r), 0, rt), ir, r); mem_held!(stmt.val, ir))
            elseif stmt isa PhiNode || stmt isa PhiCNode
                T = mem_type(SSAValue(i), ir)
                (closed_site_typed(T) || closed_keeps_type(T)) && continue
                for k in 1:length(stmt.values)
                    isassigned(stmt.values, k) || continue
                    v = stmt.values[k]
                    if stmt isa PhiCNode
                        us = v isa SSAValue ? ir[v][:stmt] : nothing
                        (us isa UpsilonNode && isdefined(us, :val)) || continue
                        v = us.val
                    end
                    mem_value!(v, T, ir, r)
                end
            elseif stmt isa PiNode
                T = widenconst(stmt.typ)
                closed_site_typed(T) || mem_value!(stmt.val, T, ir, r)
            elseif isexpr(stmt, :new)
                T = mem_type(SSAValue(i), ir)
                if T isa DataType && isconcretetype(T)
                    for k in 2:length(stmt.args)
                        k - 1 <= fieldcount(T) || break
                        mem_value!(stmt.args[k], closed_field_site(T, k - 1), ir, r)
                    end
                end
            elseif isexpr(stmt, :splatnew)
                T = mem_type(SSAValue(i), ir); A = mem_type(stmt.args[2], ir)
                if T isa DataType && isconcretetype(T) && A isa DataType && A <: Tuple
                    for k in 1:min(fieldcount(T), length(A.parameters))
                        F = A.parameters[k]; isvarargtype(F) && (F = unwrapva(F))
                        S = closed_field_site(T, k); note_used_type!(F, S); note_closed_flow!(F, S)
                    end
                end
            elseif isexpr(stmt, :foreigncall)
                length(stmt.args) >= 6 && closed_raising_foreigncall(stmt.args[1]) && mem_raised!(stmt.args[6], ir, r)
            elseif isexpr(stmt, :call)
                info = ir[SSAValue(i)][:info]; args = stmt.args
                f = singleton_type(argextype(args[1], ir))
                as = mem_answers!(Any[], info)
                if !isempty(as)
                    from = f === Core.invoke ? 0 : (f === Core.invokelatest || f === Core.finalizer) ? 2 : f === Core.invoke_in_world ? 3 : 1
                    for a in as
                        a = a::SimpleVector
                        push!(callees, a[1])
                        if f === Core._apply_iterate
                            mem_apply!(args, a, ir)
                        elseif from === 0                       # (`invoke(f, types, xs...)`)
                            (rest = Any[args[2]]; for q in 4:length(args); push!(rest, args[q]); end; mem_args!(rest, 1, a, ir, r))
                        elseif info isa ModifyOpInfo || info isa OpaqueClosureCreateInfo
                        else
                            mem_args!(args, from, a, ir, r)
                        end
                    end
                    # a split's branches: each result forgotten at the declared result
                    if info isa SplitCallInfo && info.rt isa Type && !closed_keeps_type(info.rt) && closed_typed_by_set(info.rt)
                        for a in as
                            a = a::SimpleVector
                            note_used_type!(a[3], info.rt)
                            closed_keeps_type(a[3]) || note_closed_flow!(closed_site(a[4] === nothing ? a[2] : a[4], 0, a[3]), info.rt)
                        end
                    end
                end
                f isa Core.Builtin || continue
                if f === Core.throw && length(args) >= 2
                    mem_raised!(args[2], ir, r)
                elseif f === typeassert && length(args) >= 3
                    T = mem_type(SSAValue(i), ir)
                    closed_site_typed(T) || mem_value!(args[2], T, ir, r)
                elseif f === Core.ifelse && length(args) >= 4
                    T = mem_type(SSAValue(i), ir)
                    closed_site_typed(T) || (mem_value!(args[3], T, ir, r); mem_value!(args[4], T, ir, r))
                elseif f === getfield && length(args) >= 3 && !(argextype(args[3], ir) isa Const)
                    O = mem_type(args[2], ir)
                    if O isa DataType && O <: Tuple
                        T = mem_type(SSAValue(i), ir)
                        for F in O.parameters
                            isvarargtype(F) && (F = unwrapva(F))
                            note_used_type!(F, T); note_closed_flow!(F, T)
                        end
                    end
                elseif contains_is((Core.memoryrefset!, Core.memoryrefswap!, Core.memoryrefsetonce!, Core.memoryrefreplace!), f)
                    k = f === Core.memoryrefreplace! ? 4 : 3
                    length(args) >= k || continue
                    R = mem_type(args[2], ir)
                    R isa DataType && R <: GenericMemoryRef &&
                        mem_value!(args[k], isconcretetype(R) ? closed_site(R, 0, R.parameters[2]) : R.parameters[2], ir, r)
                elseif contains_is((setglobal!, Core.swapglobal!, Core.setglobalonce!), f) && length(args) >= 4
                    mem_store!(args[2], args[3], args[4], ir, r)
                elseif f === Core.replaceglobal! && length(args) >= 5
                    mem_store!(args[2], args[3], args[5], ir, r)
                elseif contains_is((modifyfield!, Core.modifyglobal!, Core.memoryrefmodify!), f) && length(args) >= (f === Core.memoryrefmodify! ? 4 : 5)
                    # (`modifyfield!(x, name, op, y)`: the result of `op(old, y)` goes to the place, the old value and `y` to `op`)
                    P = nothing
                    if f === Core.memoryrefmodify!
                        R = mem_type(args[2], ir)
                        R isa DataType && R <: GenericMemoryRef && isconcretetype(R) && (P = closed_site(R, 0, R.parameters[2]))
                    elseif f === modifyfield!
                        O = mem_type(args[2], ir); nm = argextype(args[3], ir)
                        O isa DataType && isconcretetype(O) && nm isa Const && (P = mem_field(O, nm, nothing))
                    else
                        P = mem_global(argextype(args[2], ir), argextype(args[3], ir))
                        P === nothing || push!(MEMS.buf::Vector{Any}, 4, (closed_global_place(argextype(args[2], ir).val, argextype(args[3], ir).val)::Pair).first, nothing)
                    end
                    (P isa ClosedSite || P isa Type) || continue
                    for a in as
                        a = a::SimpleVector
                        note_used_type!(a[3], P)
                        closed_keeps_type(a[3]) || note_closed_flow!(closed_site(a[4] === nothing ? a[2] : a[4], 0, a[3]), P)
                        mi = a[2]::MethodInstance; spec = unwrap_unionall(mi.specTypes)
                        spec isa DataType && length(spec.parameters) == 3 || continue
                        closed_keeps_type(spec.parameters[2]) || (note_used_type!(closed_place_type(P), closed_site(mi, 2, spec.parameters[2])); note_closed_flow!(P, closed_site(mi, 2, spec.parameters[2])))
                        closed_keeps_type(spec.parameters[3]) || mem_value!(args[f === Core.memoryrefmodify! ? 4 : 5], closed_site(mi, 3, spec.parameters[3]), ir, r)
                    end
                elseif contains_is((setfield!, Core.swapfield!, Core.setfieldonce!, Core.replacefield!), f)
                    k = f === Core.replacefield! ? 5 : 4
                    length(args) >= k || continue
                    O = mem_type(args[2], ir); nm = argextype(args[3], ir)
                    if O isa DataType && isconcretetype(O) && nm isa Const
                        fi = nm.val isa Symbol ? fieldindex(O, nm.val, false) : nm.val isa Int ? nm.val : 0
                        1 <= fi <= fieldcount(O) && mem_value!(args[k], closed_field_site(O, fi), ir, r)
                    end
                end
            end
        end
        MEMS.buf = nothing
        return svec(buf, callees, r.linfo)
    end
    # --- where the optimizer takes a frame
    function optimize_passes(interp::AbstractInterpreter, opt::OptimizationState, caller::InferenceResult)
        MEMS.cur = closed_build(interp) ? caller : nothing
        MEMS.cur === nothing || (MEMS.nopt += 1)
        return mem0_optimize_passes(interp, opt, caller)
    end
    function ssa_inlining_pass!(ir::IRCode, state::InliningState, propagate_inbounds::Bool)
        r = MEMS.cur; MEMS.cur = nothing
        if r isa InferenceResult && MEM !== :base
            t = _time_ns()
            fr = mem_read!(ir, r)
            MEMS.frames[r] = fr
            isdefined(r, :ci) && (MEMS.frames[r.ci] = fr)
            mem_general(r) && (MEMS.bymi[r.linfo] = fr)
            push!(MEMS.all, fr)
            if MEM === :live
                n = closed_tables().used_pairs
                mem_put!(fr, false, MEM_SEEN)
                closed_tables().used_pairs > n && closed_memo_reset!()
            end
            MEMS.tread += _time_ns() - t
        end
        return mem0_ssa_inlining_pass!(ir, state, propagate_inbounds)
    end
    const MEM_SEEN = IdSet{Any}()
    # --- the notes applied
    function mem_put!(fr::SimpleVector, startup::Bool, seen::IdSet{Any})
        notes = fr[1]::Vector{Any}; closed_tables().noting = fr[3]
        for k in 1:3:length(notes)
            c = notes[k]::Int; a = notes[k+1]; P = notes[k+2]
            if c === 1; note_used_type!(a, P)
            elseif c === 2; note_closed_flow!(a, P)
            elseif c === 3; closed_tables().globals_read[a] = P
            elseif c === 4; startup && push!(closed_tables().globals_at_startup, a)
            elseif c >= 5 && MEM_PLACES
                mem_walk!(a, c === 5 ? P : typeof(a), seen)
            elseif c === 5
                note_used_type!(typeof(a), P)
                (a in seen) || (push!(seen, a); closed_note_constant!(a, typeof(a), 0))
            else
                (a in seen) || (push!(seen, a); closed_note_constant!(a, typeof(a), 0))
            end
        end
        return nothing
    end
    # the frames that the code instances of `roots` reach, by the answers their calls took
    function mem_reach(roots::Vector{Any}, missed)
        seen = IdSet{Any}(); work = copy(roots)
        while !isempty(work)
            x = pop!(work)
            fr = get(MEMS.frames, x, nothing)
            if fr === nothing && !(x isa InferenceResult && !mem_general(x))
                mi = x isa InferenceResult ? x.linfo : x isa CodeInstance ? get_ci_mi(x) : x
                fr = get(MEMS.bymi, mi, nothing)
                fr === nothing && missed !== nothing && x isa CodeInstance && !use_const_api(x) && push!(missed, x)
            end
            (fr === nothing || fr in seen) && continue
            push!(seen, fr)
            append!(work, fr[2]::Vector{Any})
        end
        return seen
    end
    function mem_apply_round!(codeinfos::Vector{Any})
        t = _time_ns(); n = closed_tables().used_pairs
        roots = Any[]; start = Any[]
        for x in codeinfos
            x isa CodeInstance || continue
            push!(roots, x)
            m = get_ci_mi(x).def; m isa Method && m.name === :__init__ && push!(start, x)
        end
        startup = mem_reach(start, nothing)
        MEMS.missed = Any[]
        reached = mem_reach(roots, MEMS.missed); MEMS.reached = length(reached)
        seen = IdSet{Any}()
        for fr in (MEM === :union || MEM === :pre ? reached : MEMS.all); mem_put!(fr, fr in startup, seen); end
        for (gr, P) in closed_tables().globals_read
            gr in closed_tables().globals_at_startup && continue
            gr = gr::GlobalRef
            # (in the latest world: the compiler's own has no global that a package or the program made)
            if MEM_PLACES
                Core.invokelatest(isdefinedglobal, gr.mod, gr.name) && mem_walk!(Core.invokelatest(getglobal, gr.mod, gr.name), P, seen)
                continue
            end
            isdefinedglobal(gr.mod, gr.name) && closed_note_constant!(getglobal(gr.mod, gr.name), P, 0)
        end
        grew = closed_tables().used_pairs > n
        grew && closed_memo_reset!()
        MEMS.tapply += _time_ns() - t
        return grew
    end
    # (c): the calls of the optimised code that raise `MethodError` at concrete types that a method takes, one of them a member of a set that was split and
    # not counted in it. (Without the last condition a split whose `isa` the optimizer did not fold trips: its last branch is dead.)
    function mem_uncounted(@nospecialize(T))
        for (X, n) in closed_tables().candidate_counts
            X === ClosedRaised && continue
            T <: X || continue
            cs = closed_candidates(X)
            cs === nothing || contains_is(cs, T) || return true
        end
        return false
    end
    function mem_trip(codeinfos::Vector{Any})
        out = Any[]; mi = nothing; world = get_world_counter()
        for item in codeinfos
            item isa CodeInstance && (mi = get_ci_mi(item); continue)
            item isa CodeInfo && item.ssavaluetypes isa Vector{Any} && item.slottypes isa Vector{Any} || continue
            sp = sptypes_from_meth_instance(mi)
            for stmt in item.code
                isexpr(stmt, :call) && length(stmt.args) >= 3 || continue
                g = stmt.args[1]; g isa GlobalRef && g.name === :throw_methoderror || continue
                ts = Any[widenconst(argextype(stmt.args[k], item, sp, item.slottypes)) for k in 2:length(stmt.args)]
                all(t -> t isa DataType && (isconcretetype(t) || isType(t)), ts) || continue
                sig = Tuple{ts...}
                m = ccall(:jl_gf_invoke_lookup, Any, (Any, Any, UInt), sig, nothing, world)
                m === nothing || !any(mem_uncounted, ts[2:length(ts)]) || push!(out, svec(sig, mi))
            end
        end
        return out
    end
    function closed_note_used!(codeinfos::Vector{Any})
        t = closed_tables(); n = t.used_pairs; MEMS.infer = false
        tinf = _time_ns() - MEMS.t0
        MEM === :base || MEM === :union ? mem0_closed_note_used!(codeinfos) : nothing
        MEM === :base || mem_apply_round!(codeinfos)
        MEMS.round += 1; MEMS.ntotal += MEMS.nopt
        MEMS.trip = MEM_NAMES ? mem_trip(codeinfos) : Any[]
        MEMS.last = Any[]; k = 0
        for (X, c) in t.candidate_counts
            cs = closed_candidates(X); cs === nothing && continue
            cs = Any[C for C in cs if X === ClosedRaised || C <: X]; k += length(cs); push!(MEMS.last, svec(X, c, cs))
        end
        Core.println(Core.stderr, "MEM|", MEM, "|round ", MEMS.round, "|frames ", MEMS.nopt, "|seconds ", Float64(tinf) / 1e9, "|reading ", Float64(MEMS.tread) / 1e9, "|applying ",
                     Float64(MEMS.tapply) / 1e9, "|sets ", length(MEMS.last), "|members ", k, "|no member is a fact ", t.no_member, "|code instances ", length(codeinfos), "|frames reached ", MEMS.reached, "|without notes ", length(MEMS.missed), "|walked ", MEM_WALKED[1])
        MEMS.nopt = 0; MEMS.tread = UInt64(0); MEMS.tapply = UInt64(0); MEMS.t0 = _time_ns()
        return t.used_pairs > n
    end
    function mem_report()
        isempty(MEMS.last) && return nothing
        Core.println(Core.stderr, "MEM|", MEM, "|END|rounds ", MEMS.round, "|frames ", MEMS.ntotal, "|seconds ", Float64(_time_ns() - MEMS.tstart) / 1e9, "|sets ", length(MEMS.last))
        if MEM_NAMES
            for x in MEMS.last, C in (x::SimpleVector)[3]; Core.println(Core.stderr, "MEMBER|", (x::SimpleVector)[1], "|", C, "|", mem_why(C)); end
            for x in MEMS.missed; Core.println(Core.stderr, "NONOTES|", x); end
            for x in MEMS.trip; Core.println(Core.stderr, "TRIP|", (x::SimpleVector)[1], "|in ", (x::SimpleVector)[2]); end
        end
        MEMS.last = Any[]
        return nothing
    end
    mem_why(@nospecialize(C)) = length(get(() -> Any[], closed_tables().used_at, C))
    # --- the rounds' ends
    function closed_note_runtime!()
        MEMS.round = 0; MEMS.ntotal = 0; MEMS.nopt = 0; MEMS.tread = UInt64(0); MEMS.tapply = UInt64(0); MEMS.last = Any[]
        MEMS.first = IdDict{Any,Int}(); MEMS.infer = true; empty!(MEM_SEEN); MEMS.t0 = MEMS.tstart = _time_ns()
        mem0_closed_note_runtime!()
        # (frames that the build's process inferred by the closed rules before the rounds: their code is used, so their notes count)
        length(MEMS.all) == 0 || Core.println(Core.stderr, "MEM|", MEM, "|before the rounds|frames ", length(MEMS.all))
        if MEM === :live
            for fr in MEMS.all; mem_put!(fr::SimpleVector, false, MEM_SEEN); end
            closed_memo_reset!()
        end
        return nothing
    end
    closed_note_result!(@nospecialize(rt), @nospecialize(P), @nospecialize(interp = nothing), @nospecialize(sv = nothing), @nospecialize(info = nothing)) =
        MEM === :pre || MEM === :all ? nothing : mem0_closed_note_result!(rt, P, interp, sv, info)
    function closed_candidates(@nospecialize(p))
        c = mem0_closed_candidates(p)
        if MEM === :live && MEMS.infer && c !== nothing
            n = length(c::Vector{Any}); MEMS.first[p] = min(get(MEMS.first, p, n), n)
        end
        return c
    end
    function closed_candidates_grew(changed::Bool = false)
        MEM === :live || return mem0_closed_candidates_grew(changed)
        for (X, n) in MEMS.first
            c = closed_candidates(X)
            c !== nothing && length(c::Vector{Any}) > n && return true
        end
        return changed && mem0_closed_candidates_grew(changed)
    end
    function closed_build_reinfer!(world::UInt, stale::Union{Nothing,IdSet{Any}} = nothing, @nospecialize(owner = nothing))
        MEMS.first = IdDict{Any,Int}(); MEMS.infer = true
        MEM_NM && (closed_tables().no_member_met = false)       # (every instance that met a split is inferred again, and says it again)
        return mem0_closed_build_reinfer!(world, stale, owner)
    end
    function closed_used_reset!(t::ClosedTables = closed_tables())
        MEMS.last === nothing || mem_report()
        return mem0_closed_used_reset!(t)
    end
    closed_report_saturated() = (mem_report(); MEMS.all = Any[]; mem0_closed_report_saturated())
end)
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
