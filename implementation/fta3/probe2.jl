# E-597 (W-192 FT-A3, the design revised after its review): E-596's probe as the review extended it
# (`../fta3-review/probe.jl`), with the revision's rules, each marked `(revision)` and on by default (`FTA3_REV=0` turns
# them off): B2's rule for constant frames, B3's rule for a lookup the inliner cannot split, B5's ambiguous lookup, the
# targets of a call left to dispatch, and keys by callee as well as line. The rest as E-596.
#
# E-596 (W-192 FT-A3, move 3's design probe): the record of each inferred call against the present readers.
# The record is written by inference (julia branch `fta3`, `Compiler.CALL_RECORD`); the design's columns are derived from
# it here, and each reader's answer is compared with a query on them. Counts, no timings. See README.md.
#     julia -t1 --startup-file=no --project=<env> probe.jl rows|box|tablecore [row ids…]
using TraitWorld, Test
const CC = Base.Compiler
const TW = TraitWorld
const V = CC.TrimVerifier
const HERE = @__DIR__
const CORPUS = joinpath(HERE, "..", "must-refuse", "rows")

isdefined(CC, :CALL_RECORD) || error("this Julia has no call record (julia branch fta3)")
isdefined(TW, :_BOUNDARY_TAP) || error("this TraitWorld has no boundary tap (TraitWorld branch fta3)")
tbl() = CC.CALL_RECORD[]::CC.CallRecordTable
record_on!() = (CC.CALL_RECORD[] = CC.CallRecordTable(); TW._BOUNDARY_TAP[] = Any[]; nothing)

const OUT = Ref{IO}(stdout)
say(xs...) = (println(OUT[], xs...); flush(OUT[]))

# ---------------------------------------------------------------------------------------------------------------------
# The record's derived columns

meth(rec) = rec.mi.def isa Method ? rec.mi.def::Method : nothing
function rec_loc(rec, pc::Int)
    nodes = try Base.IRShow.buildLineInfoNode(rec.src.debuginfo, nothing, pc) catch; Any[] end
    m = meth(rec)
    isempty(nodes) && return (m === nothing ? "?" : basename(string(m.file)), m === nothing ? 0 : Int(m.line))
    n = last(nodes)
    return (basename(string(n.file)), Int(n.line))
end

# the statements of the code as written on a path that returns (a statement typed `Union{}` ends its block's flow)
function returning_mask(src::Core.CodeInfo)
    code = src.code
    n = length(code)
    sv = src.ssavaluetypes isa Vector ? src.ssavaluetypes : Any[Any for _ in 1:n]
    cfg = CC.compute_basic_blocks(code)
    nb = length(cfg.blocks)
    bot(i) = (i <= length(sv) && sv[i] === Union{})
    hasbot = [any(bot, cfg.blocks[b].stmts) for b in 1:nb]
    term(b) = code[last(cfg.blocks[b].stmts)]
    retb(b) = (t = term(b); t isa Core.ReturnNode && isdefined(t, :val))
    cont = falses(nb)
    changed = true
    while changed
        changed = false
        for b in nb:-1:1
            cont[b] && continue
            hasbot[b] && continue
            if retb(b) || any(s -> s >= 1 && cont[s], cfg.blocks[b].succs)
                cont[b] = true; changed = true
            end
        end
    end
    mask = falses(n)
    for b in 1:nb
        tail_ok = retb(b) || any(s -> s >= 1 && cont[s], cfg.blocks[b].succs)
        for i in reverse(cfg.blocks[b].stmts)
            bot(i) && (tail_ok = false)
            mask[i] = tail_ok
        end
    end
    return mask
end

const SETTLED = (:fact, :split_closed, :operation, :declared, :callable, :builtin, :folded)
const UNSETTLED = (:rtsite, :dynamic, :nomethod, :uncompileable)

has_typevar(sp) = any(x -> x isa TypeVar, sp)
const REV = get(ENV, "FTA3_REV", "1") == "1"
# the first reading of B3 (a lookup with two matches at signatures that are no dispatch tuple left to dispatch), refuted on
# `ODECore` by E-597 run q2 (402 verifier faults lost): this Julia's inliner splits such a lookup (`compute_inlining_cases`
# tests `validate_sparams` and `spec_types <: sig`, not dispatch tuples). Kept as `FTA3_B3=1` for the record
const B3 = get(ENV, "FTA3_B3", "0") == "1"
# B3's rule as named by E-597 run q6: a call left to dispatch reaches only the cases the inliner emits (rule 8)
const RULE8 = get(ENV, "FTA3_RULE8", "1") in ("1", "2")
# `FTA3_RULE8=2`: rule 8 at a splat of unknown length, a lookup that does not cover and an ambiguous one, not at a lookup
# with unknown static parameters, which a closed build invokes at the call's types (compiler §7.6; E-597 run q7 lost 134
# of the verifier's faults with it)
const RULE8_TV = get(ENV, "FTA3_RULE8", "1") == "1"
# `FTA3_AMBTARGETS=1`: an ambiguous lookup keeps its targets (E-597 run q9: whether the closed build compiles them, open
# issue 282's `convert(Union{Nothing, X}, x)`)
const AMB_TARGETS = get(ENV, "FTA3_AMBTARGETS", "0") == "1"
# (revision, B3) the union split's rule (`analyze_single_call!`): every match at a dispatch tuple is a case the inliner
# tests by `isa`; one match at a signature that is no dispatch tuple, covering, is the fallback it invokes; a second such
# match, or one that does not cover, leaves the call to dispatch, and its instances are not compiled through this call
function split_bails(infos)
    n = 0; nd = 0
    for x in infos, m in x.results.matches
        n += 1
        if !Base.isdispatchtuple((m::Core.MethodMatch).spec_types)
            nd += 1
            m.fully_covers || return true
        end
    end
    return n > 1 && nd >= 2
end
function kind_of_matches(info)
    if info isa CC.MethodMatchInfo
        r = info.results
        isempty(r.matches) && return :nomethod
        # (revision, B5) a lookup flagged ambiguous is left to dispatch: the inliner has no case for it
        # (`compute_inlining_cases` returns nothing) and the code's `nodyncall` is cleared; at a dispatch tuple it is also
        # rule 15's "no method" (compiler §2.7). (E-597 run q2 read it as "no method" at a dispatch tuple: rows U1 and U9's
        # six cleared bits stayed unexplained)
        r.ambig && return REV ? :dynamic : :nomethod
        info.fullmatch || return :dynamic
        REV && B3 && split_bails(Any[info]) && return :dynamic
        any(m -> has_typevar((m::Core.MethodMatch).sparams), r.matches) && return :uncompileable
        return :fact
    elseif info isa CC.UnionSplitInfo
        ks = Symbol[kind_of_matches(x) for x in info.split]
        :dynamic in ks && return :dynamic
        :nomethod in ks && return (all(==(:nomethod), ks) ? :nomethod : :dynamic)
        REV && B3 && split_bails(info.split) && return :dynamic
        :uncompileable in ks && return :uncompileable
        return :fact
    end
    return :other
end

const LATEST = (Core._call_latest, Core.invoke_in_world)
# what settled a statement's call (the design's column `kind`), from its info, callee and the frame's policy
# a splat the optimizer rewrites into a direct call (`inline_apply!`): every splatted argument of known length (a tuple
# type without a vararg, a constant tuple, or an iteration inference completed)
function splat_known(c, info)
    for i in 4:length(c.argtypes)
        a = c.argtypes[i]
        a isa Core.Const && (a.val isa Tuple || a.val isa Core.SimpleVector) && continue
        t = CC.widenconst(a)
        (t isa DataType && t.name === Tuple.name && !Base.isvatuple(t)) && continue
        if info isa CC.ApplyCallInfo && i - 3 <= length(info.arginfo)
            ai = info.arginfo[i-3]
            (ai !== nothing && ai.complete) && continue
        end
        return false
    end
    return true
end
# the forms the optimizer makes builtins of (`late_inline_special_case!`): `!==`, `>:`, `TypeVar`, `UnionAll`
special_builtin(@nospecialize(f), n::Int) =
    (n == 3 && (f === Core.:(!==) || f === Core.:(>:))) || f === TypeVar || f === UnionAll
function stmt_kind(rec, s)
    info = s.info
    f = isempty(s.calls) ? nothing : s.calls[1].f
    c1 = isempty(s.calls) ? nothing : s.calls[1]
    if c1 !== nothing && c1.kind === :known
        special_builtin(f, length(c1.argtypes)) && return :builtin
        f === Core._apply_iterate && (info isa CC.ApplyCallInfo || info isa CC.UnionSplitApplyCallInfo) &&
            !splat_known(c1, info) && return :dynamic
    end
    # a call inference evaluated to a small constant, with effects that let the optimizer fold it
    if s.rt isa Core.Const && CC.is_effect_free(s.effects) && CC.is_nothrow(s.effects) &&
       (isbits(s.rt.val) || s.rt.val isa Symbol || s.rt.val isa Type)
        return :folded
    end
    if info isa CC.DeclaredResultInfo
        return info.open ? :open : info.declared ? :declared : :operation
    elseif info isa CC.SplitCallInfo
        return info.closed ? :split_closed : :operation
    elseif info isa CC.CallableCallInfo
        return info.open ? :open : :callable
    elseif info isa CC.ConstCallInfo
        return kind_of_matches(info.call)
    elseif info isa CC.MethodMatchInfo || info isa CC.UnionSplitInfo
        return kind_of_matches(info)
    elseif info isa CC.InvokeCallInfo
        return has_typevar(info.match.sparams) ? :uncompileable : :fact
    elseif info isa CC.ApplyCallInfo
        k = stmt_kind(rec, (; info = info.call, calls = s.calls[2:end], rt = s.rt, effects = s.effects))
        return k === :other ? :fact : k
    elseif info isa CC.UnionSplitApplyCallInfo
        ks = Symbol[stmt_kind(rec, (; info = x, calls = s.calls, rt = s.rt, effects = s.effects)) for x in info.infos]
        for k in (:dynamic, :nomethod, :uncompileable, :rtsite)
            k in ks && return k
        end
        return :fact
    elseif info isa CC.NoCallInfo
        if f isa Core.Builtin || f isa Core.IntrinsicFunction
            f === Core._apply_iterate && return :dynamic
            any(g -> g === f, LATEST) && return :dynamic
            f === Core.invoke && return :dynamic
            return :builtin
        end
        rec.facts && !CC.is_nortsite(s.effects) && return :rtsite
        return :dynamic
    elseif info isa CC.ReturnTypeCallInfo || info isa CC.GlobalAccessInfo || info isa CC.FinalizerInfo ||
           info isa CC.ModifyOpInfo || info isa CC.OpaqueClosureCreateInfo
        return :builtin
    elseif info isa CC.MethodResultPure || info isa CC.OpaqueClosureCallInfo || info isa CC.InvokeCICallInfo ||
           info isa CC.VirtualMethodMatchInfo
        return :fact
    end
    return :other
end

# the code instances (and constant results) a statement's call reaches, by the code as written: the instance a call
# invokes, never a constant's frame (a call not inlined runs the instance's code, every branch of it)
function stmt_targets(s)
    out = Any[]
    info = s.info
    # (revision, rule 3) a call inference evaluated to a constant the optimizer puts in its place reaches nothing
    if REV && hasproperty(s, :rt) && hasproperty(s, :effects) && s.rt isa Core.Const && CC.is_effect_free(s.effects) &&
       CC.is_nothrow(s.effects) && (isbits(s.rt.val) || s.rt.val isa Symbol || s.rt.val isa Type)
        return out
    end
    # (revision, rule 8) a splat left to dispatch (an argument of unknown length) reaches nothing
    if REV && RULE8 && (info isa CC.ApplyCallInfo || info isa CC.UnionSplitApplyCallInfo) && hasproperty(s, :calls) &&
       !isempty(s.calls) && s.calls[1].f === Core._apply_iterate && !splat_known(s.calls[1], info)
        return out
    end
    if info isa CC.UnionSplitApplyCallInfo
        for x in info.infos
            append!(out, stmt_targets((; info = x.call)))
        end
        return out
    end
    info isa CC.ApplyCallInfo && (info = info.call)
    info isa CC.SplitCallInfo && (info = info.info)
    if info isa CC.ConstCallInfo
        # a call evaluated at inference (its result a constant) is its constant
        all(r -> r isa CC.ConcreteResult, info.results) && return out
        # (revision, B2) the constant's frame where it is settled below and the instance is not, and the callee can be
        # inlined; such a call is the one the record marks to be inlined
        if REV && info.call isa CC.MethodMatchInfo && CTX[] !== nothing
            ms = info.call.results.matches
            if length(ms) == length(info.results) && !(B3 && split_bails(Any[info.call]))
                for (i, m) in enumerate(ms)
                    e = i <= length(info.call.edges) ? info.call.edges[i] : nothing
                    inst = e isa Core.CodeInstance ? e : CC.specialize_method(m::Core.MethodMatch)
                    cr = info.results[i]
                    cfr = cr isa CC.ConstPropResult ? cr.result : cr isa CC.VolatileInferenceResult ? cr.inf_result : nothing
                    if cfr !== nothing && reads_constant_frame(m::Core.MethodMatch, cfr, inst)
                        push!(out, cfr); MARKED[] += 1
                    else
                        push!(out, inst)
                        # (revision, B2's completion) where neither the constant's frame nor the instance is settled below,
                        # the build may compile either (it inlines the frame or invokes the instance): the record reads both
                        (BOTH_UNSETTLED && cfr !== nothing && both_unsettled(cfr, inst)) && (push!(out, cfr); BOTH[] += 1)
                    end
                end
                return out
            end
        end
        # the variant rule (`FTA3_CONSTFRAME=1`): a call of a function that forces constant propagation (Base's field
        # accessors by name, `getproperty`, `setproperty!`) is read at its constant's frame
        if CONSTFRAME && info.call isa CC.MethodMatchInfo
            ms = info.call.results.matches
            if length(ms) == length(info.results) && all(i -> info.results[i] isa CC.ConstPropResult && (CONSTFRAME_ALL || forces_constprop(ms[i].method)), 1:length(ms))
                for r in info.results
                    push!(out, (r::CC.ConstPropResult).result)
                end
                return out
            end
        end
        info = info.call
    end
    if info isa CC.MethodMatchInfo || info isa CC.UnionSplitInfo
        xs = info isa CC.MethodMatchInfo ? Any[info] : Any[info.split...]
        bails = REV && B3 && split_bails(xs)
        nall = sum(x -> length(x.results.matches), xs)
        # (revision, B3's rule, rule 8) a lookup the inliner does not split whole (not covering; static parameters unknown
        # at more than the one covering match it revisits; ambiguous) keeps only the cases at dispatch tuples with known
        # static parameters (`compute_inlining_cases`: `filter!(isdispatchtuple, cases)`); the rest is left to dispatch
        # and the build compiles nothing through it
        if REV && RULE8
            ninvalid = 0; covered = true; anyamb = false
            for x in xs
                x.results.ambig && (anyamb = true)
                x.fullmatch || (covered = false)
                for m in x.results.matches
                    has_typevar(m.sparams) && (m.fully_covers ? (ninvalid += 1) : (covered = false))
                end
            end
            if anyamb || !covered || (RULE8_TV && ninvalid >= 2)
                for x in xs, (i, m) in enumerate(x.results.matches)
                    (anyamb || (RULE8_TV && has_typevar(m.sparams)) || !Base.isdispatchtuple(m.spec_types)) && continue
                    e = i <= length(x.edges) ? x.edges[i] : nothing
                    push!(out, e isa Core.CodeInstance ? e : CC.specialize_method(m::Core.MethodMatch))
                end
                return out
            end
        end
        for x in xs, (i, m) in enumerate(x.results.matches)
            # (revision, B3) a call left to dispatch reaches only the cases the inliner emits: the matches at dispatch
            # tuples; a single match whose static parameters are unknown is left to dispatch and reaches nothing
            REV && bails && !Base.isdispatchtuple(m.spec_types) && continue
            REV && nall == 1 && has_typevar(m.sparams) && continue
            REV && !AMB_TARGETS && x.results.ambig && continue
            e = i <= length(x.edges) ? x.edges[i] : nothing
            push!(out, e isa Core.CodeInstance ? e : CC.specialize_method(m::Core.MethodMatch))
        end
    elseif info isa CC.InvokeCallInfo
        push!(out, info.edge isa Core.CodeInstance ? info.edge : CC.specialize_method(info.match))
    end
    return out
end

const CONSTFRAME = get(ENV, "FTA3_CONSTFRAME", "0") in ("1", "2")
# (review) every call into which inference propagated constants read at its constant's frame: an upper bound of what a
# rule for constant frames removes, and a test of whether the build inlines them (a verifier-only fault where it does not)
const CONSTFRAME_ALL = get(ENV, "FTA3_CONSTFRAME", "0") == "2"
function forces_constprop(m::Method)
    u = Base.unwrap_unionall(m.sig)
    (u isa DataType && !isempty(u.parameters)) || return false
    F = u.parameters[1]
    F isa DataType || return false
    return F.name.constprop_heuristic == Core.FORCE_CONST_PROP
end
# (revision, B2) the context of one closed check's reach: its owner and index, and the memo of "settled below"
const CTX = Ref{Any}(nothing)
const SETTLED_MEMO = IdDict{Any,Bool}()
const MARKED = Ref(0)
# whether a record and everything its rows reach is settled (no run-time site, no call left to dispatch, no "no method");
# a record met again on the way (a cycle) counts as settled until it is decided
function settled_below(rec)
    rec === nothing && return false
    haskey(SETTLED_MEMO, rec) && return SETTLED_MEMO[rec]
    SETTLED_MEMO[rec] = true
    owner, idx = CTX[]
    ok = true
    for (pc, s) in stmts(rec)
        k = stmt_kind(rec, s)
        if !(k in SETTLED || k === :open)
            ok = false; break
        end
        for t in stmt_targets(s)
            tr = target_record(t, owner, idx)
            # (a callee with no record, compiled before the record was on: its code's own bits, the design's `below`)
            if !(tr === nothing ? settled_by_bits(t, rec.facts) : settled_below(tr))
                ok = false; break
            end
        end
        ok || break
    end
    SETTLED_MEMO[rec] = ok
    return ok
end
function settled_by_bits(t, facts::Bool)
    b = instance_bits(t, facts, Base.get_world_counter())
    return b !== nothing && CC.is_nortsite(b) && CC.is_nodyncall(b)
end
# the callee can be inlined: not declared `@noinline`, no generated function, its static parameters known
function inlinable(m::Core.MethodMatch)
    meth_ = m.method
    isdefined(meth_, :generator) && return false
    has_typevar(m.sparams) && return false
    src = meth_.source
    src === nothing && return true
    return ccall(:jl_ir_flag_inlining, UInt8, (Any,), src) != 0x02
end
const BOTH_UNSETTLED = get(ENV, "FTA3_BOTH", "1") == "1"
const BOTH = Ref(0)
function both_unsettled(cres, inst)
    owner, idx = CTX[]
    crec = get(tbl().by_result, cres, nothing)
    crec === nothing && return false
    irec = target_record(inst, owner, idx)
    isettled = irec === nothing ? settled_by_bits(inst, crec.facts) : settled_below(irec)
    return !settled_below(crec) && !isettled
end
function reads_constant_frame(m::Core.MethodMatch, cres, inst)
    owner, idx = CTX[]
    inlinable(m) || return false
    crec = get(tbl().by_result, cres, nothing)
    crec === nothing && return false
    irec = target_record(inst, owner, idx)
    isettled = irec === nothing ? settled_by_bits(inst, crec.facts) : settled_below(irec)
    return settled_below(crec) && !isettled
end
# records by owner and instance (not constants' frames): the last one wins
function index_records(recs)
    idx = IdDict{Any,IdDict{Any,Any}}()
    for r in recs
        (r.constprop || r.limited) && continue
        d = get!(() -> IdDict{Any,Any}(), idx, r.owner)
        d[r.mi] = r
    end
    return idx
end
function target_record(t, owner, idx)
    t isa CC.InferenceResult && return get(tbl().by_result, t, nothing)
    if t isa Core.CodeInstance
        r = get(tbl().by_ci, t, nothing)
        r === nothing || return r
        t = CC.get_ci_mi(t)
    end
    d = get(idx, owner, nothing)
    d === nothing && return nothing
    return get(d, t, nothing)
end

stmts(rec) = ((pc, s) for (pc, s) in enumerate(rec.stmts) if s !== nothing && s.done)

# ---------------------------------------------------------------------------------------------------------------------
# Reader 4: the verifier in a check, against the record's calls not settled

function verifier_keys(errors)
    keys = Dict{Tuple{String,Int,Symbol},String}()
    for (warn, e) in errors
        e isa V.DeclaredWider && continue
        site, cls = e isa V.NoMethod ? (e.site, :nomethod) : e isa V.CallMissing ? (e, warn ? :raises : :unresolved) : (nothing, :other)
        if site === nothing
            keys[("?", 0, cls)] = sprint(show, e)
            continue
        end
        frames = V.verify_create_stackframes(site.codeinst, site.stmtidx, V.ParentMap())
        f, l = isempty(frames) ? ("?", 0) : (basename(string(frames[1].file)), Int(frames[1].line))
        txt = string(site.desc, ": ", replace(sprint(io -> V.verify_print_stmt(io, site.codeinfo, site.sptypes, site.stmtidx)), r"\s+" => " "))
        keys[(f, l, cls)] = first(txt, 200)
    end
    return keys
end

function record_reach(owner, mis, codeinfos, idx)
    start = Any[]
    for i in 1:length(codeinfos)
        ci = codeinfos[i]
        ci isa Core.CodeInstance || continue
        CC.get_ci_mi(ci) in mis || continue
        r = target_record(ci, owner, idx)
        r === nothing || push!(start, r)
    end
    seen = IdSet{Any}(); work = copy(start); missing_ = 0
    while !isempty(work)
        r = pop!(work)
        r in seen && continue
        push!(seen, r)
        for (pc, s) in stmts(r)
            for t in stmt_targets(s)
                tr = target_record(t, owner, idx)
                tr === nothing ? (missing_ += 1) : push!(work, tr)
            end
        end
    end
    return collect(seen), missing_
end

# (review) the design's `below` pruning (§2.1: "a query that follows a row down reads the callee's record only where the
# target's own bits (`nortsite`, `nodyncall`) say a fault lies there"), applied to reader 4's reach
function below_says_fault(tr)
    e = tr.result.ipo_effects
    return !CC.is_nortsite(e) || !CC.is_nodyncall(e)
end
function record_reach_pruned(owner, mis, codeinfos, idx)
    start = Any[]
    for i in 1:length(codeinfos)
        ci = codeinfos[i]
        ci isa Core.CodeInstance || continue
        CC.get_ci_mi(ci) in mis || continue
        r = target_record(ci, owner, idx)
        r === nothing || push!(start, r)
    end
    seen = IdSet{Any}(); work = copy(start)
    while !isempty(work)
        r = pop!(work)
        r in seen && continue
        push!(seen, r)
        for (pc, s) in stmts(r)
            for t in stmt_targets(s)
                tr = target_record(t, owner, idx)
                (tr === nothing || !below_says_fault(tr)) && continue
                push!(work, tr)
            end
        end
    end
    return collect(seen)
end
# (review) the design's verdict edges (§5: "every dispatch and method-table edge of the frames the check inferred"): the
# edges of every reached frame's code instance, flattened, not only of the code instances the verifier read
function verdict_edges_flat(recs)
    sigs = Set{Any}(); mis = IdSet{Any}(); standin = 0; ncis = 0
    for r in recs
        isdefined(r.result, :ci) || continue
        x = r.result.ci
        x isa Core.CodeInstance || continue
        ncis += 1
        es = isdefined(x, :edges) ? x.edges : Core.svec()
        for e in es
            if e isa Core.CodeInstance
                push!(mis, CC.get_ci_mi(e))
            elseif e isa Core.MethodInstance
                push!(mis, e)
            elseif e isa Type
                push!(sigs, e)
            end
        end
    end
    for mi in mis
        CC.has_standin(mi.specTypes) && (standin += 1)
    end
    for t in sigs
        CC.has_standin(t) && (standin += 1)
    end
    return (; cis = ncis, sigs = length(sigs), standin_sigs = standin, instances = length(mis))
end

# (review) for each fault the record names and the verifier does not, the chain of calls from an entry that reached it
function print_paths(owner, mis, codeinfos, idx, recs, vk, rk)
    parent = IdDict{Any,Any}()
    start = Any[]
    for ci in codeinfos
        ci isa Core.CodeInstance || continue
        CC.get_ci_mi(ci) in mis || continue
        r = target_record(ci, owner, idx)
        r === nothing || (push!(start, r); parent[r] = nothing)
    end
    queue = copy(start); i = 1
    while i <= length(queue)
        r = queue[i]; i += 1
        for (pc, s) in stmts(r)
            for t in stmt_targets(s)
                tr = target_record(t, owner, idx)
                (tr === nothing || haskey(parent, tr)) && continue
                parent[tr] = (r, pc, s)
                push!(queue, tr)
            end
        end
    end
    only_r = setdiff(keys(rk), keys(vk))
    n = 0; hopkinds = Dict{String,Int}()
    for r in queue
        for (pc, s) in stmts(r)
            k = stmt_kind(r, s)
            (k in SETTLED || k === :open) && continue
            cls = k === :nomethod ? :nomethod : s.rt === Union{} ? :raises : :unresolved
            f, l = rec_loc(r, pc)
            (f, l, cls) in only_r || continue
            # the hop into the first frame at a type that is no dispatch tuple, on the chain from the entry
            chain = Any[]; x = r
            while parent[x] !== nothing
                (p, ppc, ps) = parent[x]
                push!(chain, (p, ppc, ps, x)); x = p
            end
            reverse!(chain)
            hop = findfirst(h -> !Base.isdispatchtuple(h[4].mi.specTypes), chain)
            desc = hop === nothing ? "no hop to a frame at a type that is no dispatch tuple" : begin
                (p, ppc, ps, x2) = chain[hop]
                c1 = isempty(ps.calls) ? nothing : ps.calls[1]
                string("from ", p.mi, " at ", rec_loc(p, ppc), ": ", c1 === nothing ? "?" : c1.f, "(",
                       c1 === nothing ? "" : join((string(CC.widenconst(a)) for a in c1.argtypes[2:end]), ", "),
                       ") kind ", stmt_kind(p, ps), " info ", nameof(typeof(ps.info)), " into ", x2.mi)
            end
            kk = hop === nothing ? "none" : string(stmt_kind(chain[hop][1], chain[hop][3]), " ", nameof(typeof(chain[hop][3].info)))
            hopkinds[kk] = get(hopkinds, kk, 0) + 1
            if hopkinds[kk] <= 8
                say("      (review) path of ", (f, l, cls), " (", length(chain), " hops): ", first(desc, 600))
            end
            n += 1
        end
    end
    say("      (review) the hop into the first frame at a type that is no dispatch tuple, by its kind: ", hopkinds)
end

function record_keys(recs, package::Bool)
    keys = Dict{Tuple{String,Int,Symbol},String}()
    for r in recs, (pc, s) in stmts(r)
        k = stmt_kind(r, s)
        (k in SETTLED || k === :open) && continue
        k === :other && (k = :dynamic)
        cls = k === :nomethod ? :nomethod : s.rt === Union{} ? :raises : :unresolved
        f, l = rec_loc(r, pc)
        c = isempty(s.calls) ? nothing : s.calls[1]
        keys[(f, l, cls)] = string(k, " ", c === nothing ? "?" : string(c.f), "(",
                                   c === nothing ? "" : join((string(CC.widenconst(a)) for a in c.argtypes[2:end]), ", "),
                                   ") info ", nameof(typeof(s.info)), " in ", r.mi)
    end
    return keys
end

# (revision, B3) the frontier between the record's reach and the build's code: the instances whose code the build compiled
# or inlined (the verifier's code instances and every inlining scope in their debug information); each row of a frame the
# build has whose target the build has not, classified. The record's faults named alone lie past such rows.
function build_instances(codeinfos)
    out = IdSet{Any}()
    for x in codeinfos
        x isa Core.CodeInstance || continue
        mi = CC.get_ci_mi(x)
        push!(out, mi)
        di = isdefined(x, :debuginfo) ? x.debuginfo : nothing
        src = nothing
        i = findfirst(y -> y === x, codeinfos)
        i !== nothing && i < length(codeinfos) && codeinfos[i+1] isa Core.CodeInfo && (src = codeinfos[i+1])
        src === nothing && continue
        for j in 1:length(src.code)
            nodes = try Base.IRShow.buildLineInfoNode(src.debuginfo, mi, j) catch; Any[] end
            for n in nodes
                m = n.method
                m isa Core.MethodInstance && push!(out, m)
                m isa Core.CodeInstance && push!(out, CC.get_ci_mi(m))
            end
        end
    end
    return out
end
function print_frontier(owner, mis, codeinfos, idx, recs, rk, vk)
    have = build_instances(codeinfos)
    reached = IdSet{Any}(r.mi for r in recs)
    say("      (revision) the build has ", length(have), " instances (compiled or inlined); the record reaches ", length(reached),
        ", of which the build has ", count(mi -> mi in have, reached))
    kinds = Dict{String,Int}(); n = 0
    for r in recs
        r.mi in have || continue
        flags = r.src.ssaflags
        for (pc, s) in stmts(r)
            for t in stmt_targets(s)
                tr = target_record(t, owner, idx)
                tr === nothing && continue
                tr.mi in have && continue
                unused = pc <= length(flags) && (flags[pc] & CC.IR_FLAG_UNUSED) != 0
                cres = s.info isa CC.ConstCallInfo ? join(unique(string(nameof(typeof(x))) for x in s.info.results), "/") : "-"
                key = string(stmt_kind(r, s), " ", nameof(typeof(s.info)), " const ", cres, unused ? " unused" : "",
                             CC.is_removable_if_unused(s.effects) ? " removable" : "", s.rt === Union{} ? " raises" : "",
                             t isa CC.InferenceResult ? " constframe" : "", Base.isdispatchtuple(tr.mi.specTypes) ? "" : " target-abstract")
                kinds[key] = get(kinds, key, 0) + 1
                n += 1
                if kinds[key] <= 3
                    c1 = isempty(s.calls) ? nothing : s.calls[1]
                    say("      (revision) frontier ", key, ": ", rec_loc(r, pc), " in ", r.mi, " calls ",
                        c1 === nothing ? "?" : c1.f, " into ", tr.mi)
                end
            end
        end
    end
    say("      (revision) frontier rows ", n, " by kind: ", sort!(collect(kinds); by = x -> -x[2]))
    # the record's faults named alone, in frames the build has, and in frames it has not
    only = setdiff(keys(rk), keys(vk))
    inb = 0; outb = 0
    for r in recs, (pc, s) in stmts(r)
        k = stmt_kind(r, s)
        (k in SETTLED || k === :open) && continue
        cls = k === :nomethod ? :nomethod : s.rt === Union{} ? :raises : :unresolved
        f, l = rec_loc(r, pc)
        (f, l, cls) in only || continue
        r.mi in have ? (inb += 1) : (outb += 1)
    end
    say("      (revision) the record's faults named alone: in frames the build has ", inb, ", in frames it has not ", outb)
    # each fault named alone in a frame the build has not, attributed to the first frontier row on a path to it
    parent = IdDict{Any,Any}()
    queue = Any[r for r in recs if r.mi in have]
    for r in queue; parent[r] = nothing; end
    i = 1
    while i <= length(queue)
        r = queue[i]; i += 1
        for (pc, s) in stmts(r), t in stmt_targets(s)
            tr = target_record(t, owner, idx)
            (tr === nothing || haskey(parent, tr)) && continue
            parent[tr] = (r, pc, s, t)
            push!(queue, tr)
        end
    end
    att = Dict{String,Int}()
    for r in recs
        r.mi in have && continue
        haskey(parent, r) || continue
        nfaults = 0
        for (pc, s) in stmts(r)
            k = stmt_kind(r, s)
            (k in SETTLED || k === :open) && continue
            cls = k === :nomethod ? :nomethod : s.rt === Union{} ? :raises : :unresolved
            f, l = rec_loc(r, pc)
            (f, l, cls) in only && (nfaults += 1)
        end
        nfaults == 0 && continue
        x = r
        while parent[x] !== nothing && !(parent[x][1].mi in have)
            x = parent[x][1]
        end
        parent[x] === nothing && continue
        (p, ppc, ps, t) = parent[x]
        flags = p.src.ssaflags
        unused = ppc <= length(flags) && (flags[ppc] & CC.IR_FLAG_UNUSED) != 0
        cres = ps.info isa CC.ConstCallInfo ? join(unique(string(nameof(typeof(y))) for y in ps.info.results), "/") : "-"
        key = string(stmt_kind(p, ps), " ", nameof(typeof(ps.info)), " const ", cres, unused ? " unused" : "",
                     CC.is_removable_if_unused(ps.effects) ? " removable" : "", t isa CC.InferenceResult ? " constframe" : "")
        att[key] = get(att, key, 0) + nfaults
        if att[key] == nfaults
            c1 = isempty(ps.calls) ? nothing : ps.calls[1]
            say("      (revision) attribution ", key, ": ", rec_loc(p, ppc), " in ", p.mi, " calls ", c1 === nothing ? "?" : c1.f,
                " into ", x.mi)
        end
    end
    say("      (revision) the faults named alone past the frontier, by the frontier row's kind: ", sort!(collect(att); by = y -> -y[2]))
end
# (revision) each fault the verifier names and the record does not: its statement's inlining stack, each frame with whether
# the check made a record of that instance and whether the record's reach has it
function diagnose_verifier_only(owner, errors, recs, rk, parents = nothing)
    reached = IdSet{Any}(r.mi for r in recs)
    recorded = IdSet{Any}(r.mi for r in tbl().records if r.owner === owner)
    constrec = IdSet{Any}(r.mi for r in tbl().records if r.owner === owner && r.constprop)
    for (warn, e) in errors
        site = e isa V.NoMethod ? e.site : e isa V.CallMissing ? e : nothing
        site === nothing && continue
        frames = V.verify_create_stackframes(site.codeinst, site.stmtidx, V.ParentMap())
        isempty(frames) && continue
        cls = e isa V.NoMethod ? :nomethod : warn ? :raises : :unresolved
        key = (basename(string(frames[1].file)), Int(frames[1].line), cls)
        key in keys(rk) && continue
        mi0 = CC.get_ci_mi(site.codeinst)
        nodes = try Base.IRShow.buildLineInfoNode(site.codeinfo.debuginfo, mi0, site.stmtidx) catch; Any[] end
        say("      (revision) verifier only ", key, " in the code of ", mi0, " (reached ", mi0 in reached, "); its inlining stack:")
        for n in nodes
            m = n.method
            mi = m isa Core.MethodInstance ? m : m isa Core.CodeInstance ? CC.get_ci_mi(m) : nothing
            say("        ", m isa Symbol ? m : mi === nothing ? m : mi, " at ", basename(string(n.file)), ":", n.line,
                mi === nothing ? "" : string(": recorded ", mi in recorded, ", a constant's frame recorded ", mi in constrec, ", reached ", mi in reached))
        end
        # the build's callers of the code, three up, each with the record's rows at the calling line
        parents === nothing && continue
        ci = site.codeinst
        for depth in 1:3
            up = get(parents, ci, nothing)
            up === nothing && break
            (pci, pidx) = up
            pmi = CC.get_ci_mi(pci)
            pfr = V.verify_create_stackframes(pci, pidx, V.ParentMap())
            loc = isempty(pfr) ? ("?", 0) : (basename(string(pfr[1].file)), Int(pfr[1].line))
            say("        called by ", pmi, " at ", loc, " (reached ", pmi in reached, ")")
            for r in tbl().records
                (r.owner === owner && r.mi === pmi) || continue
                for (pc, st) in stmts(r)
                    rec_loc(r, pc) == loc || continue
                    c1 = isempty(st.calls) ? nothing : st.calls[1]
                    say("          the record's row: ", stmt_kind(r, st), " ", nameof(typeof(st.info)),
                        st.info isa CC.ConstCallInfo ? string(" ", [nameof(typeof(x)) for x in st.info.results]) : "",
                        " calls ", c1 === nothing ? "?" : c1.f, " targets ", length(stmt_targets(st)),
                        r.constprop ? " (a constant's frame)" : "")
                end
            end
            ci = pci
        end
    end
end

# (revision) keys with the callee's name: a second call at one line and class is told apart
fname(@nospecialize(f)) = f === nothing ? "?" : (f isa Function || f isa Type) ? string(try nameof(f) catch; f end) : string(typeof(f))
function stmt_callee_name(src, sptypes, idx)
    st = src.code[idx]; Meta.isexpr(st, :(=)) && (st = st.args[2])
    st isa Expr || return "?"
    (st.head === :call || st.head === :invoke) || return string(st.head)
    args = st.head === :invoke ? st.args[2:end] : st.args
    f = try CC.singleton_type(CC.argextype(args[1], src, sptypes)) catch; nothing end
    if f === Core.throw_methoderror && length(args) >= 2
        f = try CC.singleton_type(CC.argextype(args[2], src, sptypes)) catch; nothing end
    end
    return fname(f)
end
function verifier_keys_fine(errors)
    keys = Dict{Tuple{String,Int,Symbol,String},String}()
    for (warn, e) in errors
        e isa V.DeclaredWider && continue
        site, cls = e isa V.NoMethod ? (e.site, :nomethod) : e isa V.CallMissing ? (e, warn ? :raises : :unresolved) : (nothing, :other)
        site === nothing && continue
        frames = V.verify_create_stackframes(site.codeinst, site.stmtidx, V.ParentMap())
        f, l = isempty(frames) ? ("?", 0) : (basename(string(frames[1].file)), Int(frames[1].line))
        keys[(f, l, cls, stmt_callee_name(site.codeinfo, site.sptypes, site.stmtidx))] = first(site.desc, 120)
    end
    return keys
end
function record_keys_fine(recs)
    keys = Dict{Tuple{String,Int,Symbol,String},String}()
    for r in recs, (pc, s) in stmts(r)
        k = stmt_kind(r, s)
        (k in SETTLED || k === :open) && continue
        k === :other && (k = :dynamic)
        cls = k === :nomethod ? :nomethod : s.rt === Union{} ? :raises : :unresolved
        f, l = rec_loc(r, pc)
        c = isempty(s.calls) ? nothing : s.calls[1]
        g = c === nothing ? nothing : c.f
        # (a "no method" of a splat names the splatted function, as the verifier's `throw_methoderror` does)
        if k === :nomethod && g === Core._apply_iterate && c !== nothing && length(c.argtypes) >= 3
            g = CC.singleton_type(c.argtypes[3])
        end
        keys[(f, l, cls, fname(g))] = string(k, " in ", r.mi)
    end
    return keys
end
function compare_keys(tag, vk, rk)
    both = intersect(keys(vk), keys(rk))
    vonly = setdiff(keys(vk), keys(rk)); ronly = setdiff(keys(rk), keys(vk))
    # a "no method" the verifier names below a call that only raises is named by the record at the same line as a call that
    # only raises: the same call, met at the row's own types
    say("    reader 4 ", tag, ": verifier ", length(vk), ", record ", length(rk), "; both ", length(both),
        ", verifier only ", length(vonly), ", record only ", length(ronly))
    for k in sort!(collect(vonly)); say("      verifier only ", k, ": ", vk[k]); end
    for k in sort!(collect(ronly)); say("      record only   ", k, ": ", rk[k]); end
    return (length(vk), length(rk), length(both), length(vonly), length(ronly))
end

# ---------------------------------------------------------------------------------------------------------------------
# Reader 5: the boundary pass, replayed from the record's calls

function replay_boundary(keep, st, recs, world)
    interp = CC.NativeInterpreter(world; closed = keep)
    st2 = TW._BoundaryState(st.root, st.strict_base, TW.BoundaryUse[], Set{Any}())
    nrows = 0
    for r in recs
        r.owner === keep || continue
        m = meth(r); m === nothing && continue
        for (pc, s) in stmts(r)
            _, line = rec_loc(r, pc)
            for c in s.calls
                nrows += 1
                f = c.f
                if c.kind === :known
                    (f isa Core.Builtin || f isa Core.IntrinsicFunction) && continue
                    any(i -> (a = c.argtypes[i]; p = CC.isvarargtype(a) ? CC.unwrapva(a) : CC.widenconst(a);
                              CC.declared_open_argument(interp, p)), 2:length(c.argtypes)) || continue
                    TW._boundary_at!(st2, r.mi, m, line, f, c.argtypes)
                elseif c.kind === :gf && c.covering && keep.package
                    (f === nothing || f isa Core.Builtin || f isa Core.IntrinsicFunction) && continue
                    any(i -> (a = c.argtypes[i]; !CC.isvarargtype(a) && CC.closed_abstract_argument(interp, CC.widenconst(a))),
                        2:length(c.argtypes)) || continue
                    TW._boundary_abstract_at!(st2, r.mi, m, line, f, c.argtypes)
                end
            end
        end
    end
    ukey(u) = (u.rule, u.kind, replace(u.what, r"Opaque\{1\d{5}\}" => "Opaque{…}"))
    a = Set(ukey(u) for u in st.uses); b = Set(ukey(u) for u in st2.uses)
    return a, b, nrows
end

# ---------------------------------------------------------------------------------------------------------------------
# Readers 12 and 1: the session walk's sites and root causes; the facts inference's bits

# an assignment's value: the statement itself where it holds the call (`x = f(y)` is one statement in lowered code)
_rhs(st, i::Int) = (v = st.args[2]; v isa Expr ? Core.SSAValue(i) : v)
# the origin of an argument in the code as written; `at`: the statement that reads it (a variable's reaching definition:
# the last assignment before it in its block, where there is one; else every assignment)
function origin_class(r, @nospecialize(x), depth::Int = 0; at::Int = 0)
    depth > 6 && return :value
    m = meth(r)
    src = r.src
    if x isa Core.SlotNumber
        nargs = m === nothing ? 0 : Int(m.nargs)
        if at > 0
            cfg = CC.compute_basic_blocks(src.code)
            b = CC.block_for_inst(cfg, at)
            for i in (at - 1):-1:first(cfg.blocks[b].stmts)
                st = src.code[i]
                (Meta.isexpr(st, :(=)) && st.args[1] == x) && return origin_class(r, _rhs(st, i), depth + 1; at = i)
            end
        end
        assigns = Int[i for (i, st) in enumerate(src.code) if Meta.isexpr(st, :(=)) && st.args[1] == x]
        (x.id <= nargs && isempty(assigns)) && return :argument
        isempty(assigns) && return :value
        ts = unique!(Any[CC.widenconst(src.ssavaluetypes[i]) for i in assigns])
        length(ts) > 1 && return :phi
        return origin_class(r, _rhs(src.code[assigns[1]], assigns[1]), depth + 1; at = assigns[1])
    elseif x isa Core.Argument
        return :argument
    elseif x isa GlobalRef
        return :global
    elseif x isa Core.SSAValue
        st = src.code[x.id]
        Meta.isexpr(st, :(=)) && (st = st.args[2])
        if Meta.isexpr(st, :call)
            s = r.stmts[x.id]
            f = s === nothing || isempty(s.calls) ? nothing : s.calls[1].f
            if (f === getfield || f === getproperty) && length(st.args) >= 3
                return :field
            elseif f === getindex && s !== nothing && length(s.calls[1].argtypes) >= 2 &&
                   CC.widenconst(s.calls[1].argtypes[2]) <: Union{AbstractArray, AbstractDict}
                return :element
            elseif s !== nothing && (s.info isa CC.DeclaredResultInfo || s.info isa CC.SplitCallInfo)
                return :operation
            elseif s !== nothing && s.info isa CC.NoCallInfo
                return :dispatched
            end
            return :returns
        elseif Meta.isexpr(st, :new)
            return :new
        elseif st isa Core.SlotNumber || st isa Core.SSAValue || st isa GlobalRef
            return origin_class(r, st, depth + 1; at = x.id)
        end
        return :value
    end
    return :value
end
function cause_class(c::AbstractString)
    startswith(c, "the argument") && return :argument
    startswith(c, "the global") && return :global
    startswith(c, "a variable whose type differs") && return :phi
    startswith(c, "field `") && return :field
    startswith(c, "an element of") && return :element
    occursin("an operation declared", c) && return :operation
    occursin("dispatched when it runs", c) && return :dispatched
    occursin(" returns ", c) && return :returns
    startswith(c, "a new ") && return :new
    return :value
end

function record_sites(recs)
    sites = Dict{Tuple{String,Int,Symbol},Symbol}()
    for r in recs
        mask = returning_mask(r.src)
        for (pc, s) in stmts(r)
            mask[pc] || continue
            st = r.src.code[pc]; Meta.isexpr(st, :(=)) && (st = st.args[2])
            Meta.isexpr(st, :call) || continue
            isempty(s.calls) && continue
            c = s.calls[1]
            f = c.kind === :known ? c.f : nothing
            ft = c.kind === :known ? Core.Typeof(c.f) : CC.widenconst(c.argtypes[1])
            kind = TW._site_kind(s.info, f, ft)
            kind in (:none, :resolved) && continue
            # the first abstract argument's origin (`_site`'s first cause)
            cls = :none
            if kind === :callee
                cls = origin_class(r, st.args[1]; at = pc)
            elseif kind === :dispatch
                for k in 2:length(st.args)
                    k <= length(c.argtypes) || break
                    TW.ft_abstract(CC.widenconst(c.argtypes[k])) || continue
                    cls = origin_class(r, st.args[k]; at = pc); break
                end
            end
            f_, l = rec_loc(r, pc)
            sites[(f_, l, kind)] = cls
        end
    end
    return sites
end
function walk_sites(w)
    sites = Dict{Tuple{String,Int,Symbol},Symbol}()
    for x in w.sites
        cls = :none
        if x.kind === :callee && length(x.cause) >= 2
            cls = cause_class(x.cause[2])
        elseif x.kind === :dispatch && length(x.cause) >= 2 && startswith(x.cause[1], "argument")
            cls = cause_class(x.cause[2])
        end
        sites[(basename(string(x.file)), x.line, x.kind)] = cls
    end
    return sites
end

# reader 1: each session code instance's bits, against the rows that explain them
const BITS = Dict{Symbol,Int}(:rt_cleared => 0, :dyn_cleared => 0, :dyn_own => 0, :dyn_callee_only => 0,
                              :design_agree => 0, :design_differs => 0, :ondemand => 0)
# (review) the design's `below` (§2.1): a target's bits are the instance's the call invokes, never the constant's frame's
# (but for the variant's functions that force constant propagation, `stmt_targets`). The probe's reader 1 reads the
# call's effects instead, which are the constant's frame's where inference propagated constants.
function instance_bits(t, facts::Bool, world::UInt)
    t isa CC.InferenceResult && return t.ipo_effects
    t isa Core.CodeInstance && return CC.decode_effects(t.ipo_purity_bits)
    t isa Core.MethodInstance || return nothing
    # the callee's code of the policy a caller of this policy reaches (`mi_policy_facts_at`)
    want = t.def isa Method ? CC.mi_policy_facts_at(t, facts) : facts
    worst = nothing
    c = isdefined(t, :cache) ? t.cache : nothing
    while c isa Core.CodeInstance
        if c.owner === nothing && c.max_world == typemax(UInt) && CC.ci_policy_facts(c) == want
            worst = CC.decode_effects(c.ipo_purity_bits)
            break
        end
        c = isdefined(c, :next) ? c.next : nothing
    end
    worst === nothing || return worst
    facts = want
    # (the design's on-demand reading: an instance no caller invoked, inferred here)
    st = t.specTypes
    (st isa DataType && !isempty(st.parameters) && isdefined(st.parameters[1], :instance)) || return nothing
    f = st.parameters[1].instance
    BITS[:ondemand] += 1
    return try
        Base.invokelatest(Base.infer_effects, f, Tuple{st.parameters[2:end]...}; interp = CC.NativeInterpreter(world; facts))
    catch
        nothing
    end
end
function facts_bits(recs)
    n = 0; agree_rt = 0; agree_dyn = 0; dis = String[]
    for r in recs
        (r.owner === nothing && !r.constprop && !r.limited) || continue
        # (review) the library's and the compiler's own frames, compiled while a check ran, are not the program's code
        mm = meth(r)
        (mm !== nothing && (Base.moduleroot(mm.module) === TraitWorld || Base.moduleroot(mm.module) === CC || mm.module === CC)) && continue
        isdefined(r.result, :ci) || continue
        ci = r.result.ci
        ci.max_world == typemax(UInt) || continue
        e = CC.decode_effects(ci.ipo_purity_bits)
        mask = returning_mask(r.src)
        rt_row = false; dyn_row = false; dyn_own = false; rt_d = false; dyn_d = false
        wd = Base.get_world_counter()
        for (pc, s) in stmts(r)
            k = stmt_kind(r, s)
            (k === :rtsite || !CC.is_nortsite(s.effects)) && (rt_row = true)
            k === :rtsite && (rt_d = true)
            if mask[pc] && s.rt !== Union{} && (k in (:dynamic, :uncompileable) || (r.facts ? false : k === :rtsite))
                dyn_row = true; dyn_own = true; dyn_d = true
            end
            # (review) a statement's own call not settled (a run-time site in code compiled by facts too) on a returning path
            (mask[pc] && s.rt !== Union{} && k in UNSETTLED && !CC.is_nodyncall(s.effects)) && (dyn_d = true)
            mask[pc] && !CC.is_nodyncall(s.effects) && s.rt !== Union{} && (dyn_row = true)
            # (review) the same, with the callees' bits the design's: the instance each call invokes
            if k in SETTLED && k !== :builtin && k !== :folded
                for t in stmt_targets(s)
                    b = instance_bits(t, r.facts, wd)
                    b === nothing && continue
                    !CC.is_nortsite(b) && (rt_d = true)
                    (mask[pc] && s.rt !== Union{} && !CC.is_nodyncall(b)) && (dyn_d = true)
                end
            end
        end
        if ((!CC.is_nortsite(e)) == rt_d) && ((!CC.is_nodyncall(e)) == dyn_d)
            BITS[:design_agree] += 1
        else
            BITS[:design_differs] += 1
            say("      (review) the design's below differs: code nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e),
                "; from the instances' bits a site ", rt_d, ", a dynamic call ", dyn_d, " in ", r.mi)
        end
        # (review: how many instances have a bit cleared at all, and whether a frame's own row or only a callee's bit explains it)
        !CC.is_nortsite(e) && (BITS[:rt_cleared] += 1)
        if !CC.is_nodyncall(e)
            BITS[:dyn_cleared] += 1
            dyn_own ? (BITS[:dyn_own] += 1) : (BITS[:dyn_callee_only] += 1)
        end
        n += 1
        get(ENV, "FTA3_DEBUG", "0") == "1" && say("      (review) instance ", r.mi, " facts ", r.facts, ": code nortsite ", CC.is_nortsite(e), ", nodyncall ", CC.is_nodyncall(e), "; record rt_row ", rt_row, ", dyn_row ", dyn_row)
        a1 = (!CC.is_nortsite(e)) == rt_row
        a2 = (!CC.is_nodyncall(e)) == dyn_row
        agree_rt += a1; agree_dyn += a2
        a1 || push!(dis, string("nortsite: code ", !CC.is_nortsite(e) ? "cleared" : "set", ", record ", rt_row ? "a site" : "none", " in ", r.mi))
        a2 || push!(dis, string("nodyncall: code ", !CC.is_nodyncall(e) ? "cleared" : "set", ", record ", dyn_row ? "a dynamic call" : "none", " in ", r.mi))
    end
    return n, agree_rt, agree_dyn, dis
end

# ---------------------------------------------------------------------------------------------------------------------
# Sizes (K3): the compact record against the compressed typed code as written

function record_size(recs; package::Bool = false, interp = nothing)
    rows = 0; typed = 0; bytes = 0; code = 0; nrec = 0
    decl = 0; body = 0       # calls whose result rests on a declaration (an operation, a declared function), or on a callee's code
    for r in recs
        m = meth(r); m === nothing && continue
        nrec += 1
        cb = try length(ccall(:jl_compress_ir, Any, (Any, Any), m, r.src)::String) catch; 0 end
        code += cb
        for (pc, s) in stmts(r)
            k = stmt_kind(r, s)
            k in (:declared, :operation, :open, :callable) && (decl += 1)
            k in (:fact, :uncompileable) && (body += 1)
            for c in s.calls
                c.kind === :gf && c.f !== nothing && continue      # (the same call as its `:known` entry)
                rows += 1
                bytes += 12
                open_ = interp !== nothing && any(a -> !CC.isvarargtype(a) && CC.declared_open_argument(interp, CC.widenconst(a)), c.argtypes)
                if k in UNSETTLED || k === :other || s.rt === Union{} || open_
                    typed += 1
                    bytes += 8 * length(c.argtypes) + (k in UNSETTLED ? 4 * (length(c.argtypes) - 1) : 0)
                end
            end
        end
    end
    return (; records = nrec, rows, typed, bytes, code, decl, body)
end

# the edges a verdict would carry: the check's own frames are dropped at its end, so a verdict rests on every dispatch
# target and every method table signature its frames' edges name, each signature that holds a stand-in generalized
function verdict_edges(owner, codeinfos)
    sigs = Set{Any}(); mis = IdSet{Any}(); standin = 0
    for x in codeinfos
        x isa Core.CodeInstance || continue
        es = isdefined(x, :edges) ? x.edges : Core.svec()
        for e in es
            if e isa Core.CodeInstance
                push!(mis, CC.get_ci_mi(e))
            elseif e isa Core.MethodInstance
                push!(mis, e)
            elseif e isa Type
                push!(sigs, e)
            end
        end
    end
    for mi in mis
        CC.has_standin(mi.specTypes) && (standin += 1)
    end
    for t in sigs
        CC.has_standin(t) && (standin += 1)
    end
    return (; sigs = length(sigs), standin_sigs = standin, instances = length(mis))
end

# ---------------------------------------------------------------------------------------------------------------------
# The cases

const TOTALS = Dict{String,Vector{Int}}()
tot!(k, v...) = (t = get!(() -> zeros(Int, length(v)), TOTALS, k); t .+= collect(v); nothing)

function analyse_runs(label, r0, r1, t0, t1)
    T = tbl()
    world = Base.get_world_counter()
    idx = index_records(T.records)
    taps = TW._BOUNDARY_TAP[]::Vector{Any}
    for (k, run) in enumerate(T.runs[r0+1:r1])
        owner, mis, codeinfos, errors, parents = run
        pkg = owner isa CC.ClosedCheck && owner.package
        CTX[] = (owner, idx); empty!(SETTLED_MEMO); m0 = MARKED[]
        recs, miss = record_reach(owner, mis, codeinfos, idx)
        vk = verifier_keys(errors)
        rk = record_keys(recs, pkg)
        say("  ", label, " run ", k, " (", pkg ? "package" : "program", "'s check): ", length(mis), " entries, ",
            count(x -> x isa Core.CodeInstance, codeinfos), " code instances verified, ", length(recs), " records reached",
            miss > 0 ? string(", ", miss, " targets without a record") : "")
        c = compare_keys(pkg ? "(package)" : "(program)", vk, rk)
        get(ENV, "FTA3_PATHS", "0") == "1" && k == 1 && print_paths(owner, mis, codeinfos, idx, recs, vk, rk)
        get(ENV, "FTA3_FRONTIER", "0") == "1" && k <= 2 && print_frontier(owner, mis, codeinfos, idx, recs, rk, vk)
        diagnose_verifier_only(owner, errors, recs, rk, parents)
        tot!(pkg ? "reader 4, package" : "reader 4, program", c...)
        # (revision) keyed by callee as well as file, line and class; and the calls read at their constant's frame (B2)
        vf = verifier_keys_fine(errors); rf = record_keys_fine(recs)
        bf = intersect(keys(vf), keys(rf)); vfo = setdiff(keys(vf), keys(rf)); rfo = setdiff(keys(rf), keys(vf))
        say("    (revision) by callee as well: verifier ", length(vf), ", record ", length(rf), "; both ", length(bf),
            ", verifier only ", length(vfo), ", record only ", length(rfo), "; calls read at their constant's frame ", MARKED[] - m0)
        for x in sort!(collect(vfo)); say("      verifier only (callee) ", x, ": ", vf[x]); end
        for (n, x) in enumerate(sort!(collect(rfo))); n > 25 && (say("      …"); break); say("      record only (callee)   ", x, ": ", rf[x]); end
        tot!(pkg ? "rev: by callee, package" : "rev: by callee, program", length(vf), length(rf), length(bf), length(vfo), length(rfo))
        tot!("rev: read at the constant's frame", MARKED[] - m0)
        tot!("rev: read at both, neither settled", BOTH[])
        # (review) the reach pruned by `below`
        prec = record_reach_pruned(owner, mis, codeinfos, idx)
        pk = record_keys(prec, pkg)
        lost = setdiff(keys(rk), keys(pk)); vlost = setdiff(intersect(keys(vk), keys(rk)), keys(pk))
        say("    review, reader 4 with the reach pruned by `below`: ", length(prec), " of ", length(recs), " records; record keys ",
            length(pk), " of ", length(rk), "; keys both readers had that the pruned reach loses ", length(vlost))
        for k in sort!(collect(vlost)); say("      lost by pruning ", k, ": ", rk[k]); end
        tot!(pkg ? "review: pruned, package" : "review: pruned, program", length(rk), length(pk), length(vlost))
        fe = verdict_edges_flat(recs)
        say("    review, a verdict's edges flattened over the reach: ", fe.cis, " code instances; ", fe.instances,
            " instances and ", fe.sigs, " method-table signatures (", fe.standin_sigs, " holding a stand-in)")
        pkg && tot!("review: flat verdict edges", fe.cis, fe.instances, fe.sigs, fe.standin_sigs)
        for (keep, st) in taps[t0+1:t1]
            keep === owner || continue
            a, b, nrows = replay_boundary(keep, st, T.records, world)
            both = intersect(a, b)
            say("    reader 5: the hook's uses ", length(a), ", replayed from ", nrows, " recorded calls ", length(b),
                "; both ", length(both), ", hook only ", length(setdiff(a, b)), ", record only ", length(setdiff(b, a)))
            for u in setdiff(a, b); say("      hook only   ", u); end
            for u in setdiff(b, a); say("      record only ", u); end
            tot!("reader 5", length(a), length(b), length(both), length(setdiff(a, b)), length(setdiff(b, a)))
        end
        if pkg
            # reader 6's inputs in the module's own frames at a stand-in: its branches, and how many of their conditions are
            # a recorded call (a test as a builtin row: `isa`, `===`, `<:`, `typeof`, or a function's result)
            nb = 0; nbc = 0; ntest = 0
            root = (owner::CC.ClosedCheck).root
            for x in recs
                m = meth(x)
                (m !== nothing && root isa Module && TW._within_module(m.module, root) && CC.has_standin(x.mi.specTypes)) || continue
                for (i, st) in enumerate(x.src.code)
                    if st isa Core.GotoIfNot
                        nb += 1
                        c = st.cond
                        (c isa Core.SSAValue && x.stmts[c.id] !== nothing) && (nbc += 1)
                    end
                end
                for (pc, st) in stmts(x)
                    f = isempty(st.calls) ? nothing : st.calls[1].f
                    (f === isa || f === Core.:(===) || f === (<:) || f === typeof) && (ntest += 1)
                end
            end
            say("    reader 6's inputs: ", nb, " branches in the module's frames at a stand-in, ", nbc,
                " with a recorded call as their condition; ", ntest, " type tests as builtin rows")
            tot!("reader 6 inputs", nb, nbc, ntest)
            interp = CC.NativeInterpreter(world; closed = owner)
            sz = record_size(recs; package = true, interp)
            ve = verdict_edges(owner, codeinfos)
            say("    size: ", sz.records, " frames, ", sz.rows, " calls, ", sz.typed, " with types; compact ", sz.bytes,
                " bytes against ", sz.code, " bytes of compressed code; a verdict's edges: ", ve.instances, " instances and ", ve.sigs,
                " method-table signatures (", ve.standin_sigs, " holding a stand-in); statements whose result rests on a declaration ",
                sz.decl, ", on a callee's code ", sz.body)
            tot!("size (package checks)", sz.records, sz.rows, sz.typed, sz.bytes, sz.code)
            tot!("declaration/body", sz.decl, sz.body)
            tot!("verdict edges", ve.instances, ve.sigs, ve.standin_sigs)
        end
    end
end

function load_row(id)
    for f in sort(readdir(CORPUS))
        endswith(f, ".jl") || continue
        r = Base.include(Module(), joinpath(CORPUS, f))
        r.id == id && return r
    end
    error("no row $id")
end

const Q00 = Ref(0)
run_row(id) = run_row_nt(load_row(id))
function run_row_nt(r)
    id = r.id
    say("\n== row ", id, ": ", r.way)
    T = tbl(); taps = TW._BOUNDARY_TAP[]::Vector{Any}
    Q00[] = length(T.records)
    r0, t0 = length(T.runs), length(taps)
    # (warn, not enforce: the package defines, so that its program is checked too; the check is the same)
    src = replace(r.package, "@enforce_fully_typed" => "@warn_not_fully_typed")
    try
        Test.collect_test_logs(() -> include_string(Main, src))
    catch e
        say("  the package raised: ", first(sprint(showerror, e), 200))
    end
    analyse_runs("package", r0, length(T.runs), t0, length(taps))
    haskey(r, :program) || return
    run_program(r)
end
function run_program(r)
    T = tbl(); taps = TW._BOUNDARY_TAP[]::Vector{Any}
    Test.collect_test_logs(() -> include_string(Main, r.program))
    pname = Symbol(match(r"module\s+(\w+)", r.program).captures[1])
    P = Base.invokelatest(getglobal, Main, pname)
    mainf = Base.invokelatest(getglobal, P, :main)
    sig = Tuple{typeof(mainf), Vector{String}}
    # reader 1: the session's code, compiled
    q0 = length(T.records)
    Base.invokelatest(precompile, mainf, (Vector{String},))
    # reader 12: the walk, and the record's sites from the frames it inferred
    world = Base.get_world_counter()
    w0 = length(T.records)
    if get(ENV, "FTA3_DEBUG", "0") == "1"
        say("  (review) records made by precompile(main): ", w0 - q0)
        for x in T.records[q0+1:w0]
            say("      (review) ", x.mi, " owner ", x.owner, " facts ", x.facts, " constprop ", x.constprop, " limited ", x.limited,
                " ci ", isdefined(x.result, :ci) ? (x.result.ci.max_world == typemax(UInt) ? "valid" : "ended") : "none")
        end
        for m in Base.invokelatest(methods, mainf)
            for ci in Base.specializations(m)
                ci isa Core.MethodInstance || continue
                c = isdefined(ci, :cache) ? ci.cache : nothing
                while c isa Core.CodeInstance
                    e = CC.decode_effects(c.ipo_purity_bits)
                    say("      (review) main's code instance owner ", c.owner, " worlds ", c.min_world, ":", c.max_world == typemax(UInt) ? "∞" : c.max_world,
                        " nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e), " recorded ", haskey(T.by_ci, c))
                    c = isdefined(c, :next) ? c.next : nothing
                end
            end
        end
    end
    w = Base.invokelatest(TW._walk, sig, world)
    wsigs = Set{Any}(w.seen)
    wrecs = Any[x for x in T.records[w0+1:end] if x.owner === nothing && x.facts && !x.constprop && x.mi.specTypes in wsigs &&
                meth(x) !== nothing && meth(x).module !== TraitWorld]
    ws = walk_sites(w); rs = record_sites(wrecs)
    # the record's own rule (a call not settled on a returning path: a run-time site, a call left to dispatch, "no method"),
    # beside the walk's rule read from the record's columns (`_site_kind`, above)
    own = Dict{Tuple{String,Int},Symbol}()
    for x in wrecs
        mask = returning_mask(x.src)
        for (pc, st) in stmts(x)
            mask[pc] || continue
            k = stmt_kind(x, st)
            k in UNSETTLED || continue
            st.rt === Union{} && continue
            own[rec_loc(x, pc)] = k
        end
    end
    wl = Set((k[1], k[2]) for k in keys(ws))
    say("  reader 12, the record's own rule: ", length(own), " calls not settled on returning paths at ", length(unique(keys(own))),
        " lines; the walk's lines among them ", length(intersect(wl, keys(own))), "; lines only the record names: ",
        join((string(k[1], ":", k[2], " ", own[k]) for k in setdiff(keys(own), wl)), ", "))
    tot!("reader 12, own rule", length(own), length(intersect(wl, keys(own))))
    both = intersect(keys(ws), keys(rs))
    agree = count(k -> ws[k] === rs[k], both)
    say("  reader 12: the walk's sites ", length(ws), " (", length(w.seen), " signatures read), the record's ", length(rs),
        "; both ", length(both), " (root cause's class agrees at ", agree, "), walk only ", length(setdiff(keys(ws), keys(rs))),
        ", record only ", length(setdiff(keys(rs), keys(ws))))
    for k in setdiff(keys(ws), keys(rs)); say("      walk only   ", k, " ", ws[k]); end
    for k in setdiff(keys(rs), keys(ws)); say("      record only ", k, " ", rs[k]); end
    for k in both; ws[k] === rs[k] || say("      cause differs ", k, ": walk ", ws[k], ", record ", rs[k]); end
    tot!("reader 12", length(ws), length(rs), length(both), agree)
    # (review) the session code made since the row's package was defined (its module-end check infers its entries)
    CTX[] = (nothing, index_records(T.records)); empty!(SETTLED_MEMO)
    n, a1, a2, dis = facts_bits(T.records[(Q00[] > 0 ? Q00[] : q0)+1:w0])
    Q00[] = 0
    say("  reader 1: ", n, " session code instances; nortsite explained by a row in ", a1, ", nodyncall in ", a2,
        " (review: cumulative bits cleared ", BITS, ")")
    for d in dis; say("      ", d); end
    tot!("reader 1", n, a1, a2)
    # (for the store across sessions: the session code's calls whose result rests on a declaration, or on a callee's code)
    nd = 0; nb = 0
    for x in T.records[q0+1:w0]
        (x.owner === nothing && !x.constprop) || continue
        for (pc, s) in stmts(x)
            k = stmt_kind(x, s)
            k in (:declared, :operation, :callable) && (nd += 1)
            k in (:fact, :uncompileable) && (nb += 1)
        end
    end
    say("  session code: calls whose result rests on a declaration ", nd, ", on a callee's code ", nb)
    tot!("session declaration/body", nd, nb)
    # readers 2 and 4: the program's check
    r1 = length(T.runs)
    rep = try Base.invokelatest(fully_typed, mainf, (Vector{String},)) catch e; say("  fully_typed raised: ", first(sprint(showerror, e), 200)); nothing end
    rep === nothing || say("  the program's check: fully typed ", Base.invokelatest(isfullytyped, rep))
    analyse_runs("program", r1, length(T.runs), length(taps), length(taps))
end

# Reader 10: the box check on open issue 251's cases (experiments/implementation/w158/g-probes/artifacts.jl's module)
const BOX_CASES = raw"""
module A251
using TraitWorld
@trait_module bounded = false
struct Sol{T}; u::Vector{T}; end
@trait Y begin
    yv(y::Y)::Float64
end
@trait X begin
    xv(t::X)::Float64
    xs(t::X)::Sol
    xu(t::X)::Union{Int, Float64}
    xy(t::X)::Y
end
struct Circ; r::Float64; end
yv(c::Circ) = c.r
@implement Y Circ
struct M; end
xv(::M) = 1.0; xs(::M) = Sol([1.0]); xu(::M) = 1; xy(::M) = Circ(1.0)
@implement X M
wsol(s::Sol{Float64}, t::X) = 1.0
p1_split(t::X) = wsol(xs(t), t)
gu(x::Int, t::X) = 1.0
gu(x::Float64, t::X) = 2.0
p2_covered(t::X) = gu(xu(t), t)
gu1(x::Int, t::X) = 1.0
p2_part(t::X) = gu1(xu(t), t)
bad(t) = error("not supported: ", t)
@inline kk(x, t) = x isa Int ? 1.0 : bad(t)
@noinline kkn(x, t) = x isa Int ? 1.0 : bad(t)
p3_inlined(t::X) = kk(xu(t), t)
p3_not_inlined(t::X) = kkn(xu(t), t)
@inline g4(t, k::Int) = k > 0 ? xv(t) : sum(t)
@noinline g4n(t, k::Int) = k > 0 ? xv(t) : sum(t)
p4_inlined(t::X, k::Int) = g4(t, k)
p4_not_inlined(t::X, k::Int) = g4n(t, k)
p5_assert(t::X) = (t::M; 1.0)
p6_error(t::X) = xv(t) > 0 ? xv(t) : error("negative: ", t)
p6_throw(t::X) = xv(t) > 0 ? xv(t) : throw(ArgumentError(string("negative: ", t)))
@inline g7(t, k::Int) = k == 1 ? xv(t) : sum(t)
@noinline g7n(t, k::Int) = k == 1 ? xv(t) : sum(t)
p7_inlined(t::X) = g7(t, 1)
p7_not_inlined(t::X) = g7n(t, 1)
onlycirc(c::Circ) = c.r
p8_one(t::X) = onlycirc(xy(t))
struct C2; end; struct C3; end; struct C4; end; struct C5; end
five(c::Circ) = 1.0; five(c::C2) = 2.0; five(c::C3) = 3.0; five(c::C4) = 4.0; five(c::C5) = 5.0
p8_five(t::X) = five(xy(t))
@inline thr(x) = x isa Float64 ? x : throw(ArgumentError("no"))
p9_throw_builtin(t::X) = thr(xu(t))
gint(x::Int, t::X) = 1.0
p10_none(t::X) = gint(xs(t), t)
end
"""

atbox(T) = TW._at_box_value(CC.widenconst(T))
# the design's on-demand record: an instance without one (cached before the record was on) inferred again with it on
const ONDEMAND = Ref(0)
function ondemand_record(t, facts::Bool, world::UInt)
    mi = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t
    mi isa Core.MethodInstance || return nothing
    try
        Base.code_typed_by_type(mi.specTypes; interp = CC.NativeInterpreter(world; facts), optimize = false)
    catch
        return nothing
    end
    ONDEMAND[] += 1
    for x in Iterators.reverse(tbl().records)
        (x.mi === mi && x.owner === nothing && !x.constprop && !x.limited) && return x
    end
    return nothing
end
# the record's box faults of one frame: "no method" at a value at the box, or a call that only raises with such a
# "no method" below it along the row's target, or a call left to run time with no method at the types known
# `follow`: open issue 251's proposed reading (b): a call that passes a value at the box is followed into its callee's
# record, whether or not it only raises; a "no method" at a value at the box there is the caller's fault at its line
function record_box_faults(r, idx, world, seen = IdSet{Any}(); follow::Bool = false)
    out = Tuple{Symbol,Int}[]
    push!(seen, r)
    for (pc, s) in stmts(r)
        isempty(s.calls) && continue
        c = s.calls[1]
        f = c.kind === :known ? c.f : nothing
        ats = c.argtypes[2:end]
        any(atbox, ats) || continue
        _, line = rec_loc(r, pc)
        k = stmt_kind(r, s)
        if k === :nomethod
            push!(out, (:nomethod, line)); continue
        end
        (f isa Core.Builtin || f isa Core.IntrinsicFunction || f === Base.kwerr) && continue
        if s.rt === Union{}
            below = false
            for t in stmt_targets(s)
                tr = target_record(t, r.owner, idx)
                tr === nothing && r.owner === nothing && (tr = ondemand_record(t, r.facts, world))
                (tr === nothing || tr in seen) && continue
                any(x -> x[1] === :nomethod, record_box_faults(tr, idx, world, seen; follow)) && (below = true)
            end
            push!(out, (below ? :nomethod : :throws, line))
            continue
        end
        if follow
            below = false
            for t in stmt_targets(s)
                tr = target_record(t, r.owner, idx)
                tr === nothing && r.owner === nothing && (tr = ondemand_record(t, r.facts, world))
                (tr === nothing || tr in seen) && continue
                any(x -> x[1] === :nomethod, record_box_faults(tr, idx, world, seen; follow)) && (below = true)
            end
            below && (push!(out, (:nomethod, line)); continue)
        end
        if s.info isa CC.NoCallInfo
            ms = try Base._methods_by_ftype(Tuple{Any[CC.widenconst(a) for a in c.argtypes]...}, -1, world) catch; nothing end
            ms isa Vector && isempty(ms) && push!(out, (:nomethod, line))
        end
    end
    return out
end

function run_box()
    say("\n== open issue 251's cases: the box check (reader 10)")
    T = tbl()
    include_string(Main, BOX_CASES)
    A = Base.invokelatest(getglobal, Main, :A251)
    world = Base.get_world_counter()
    for n in sort!([n for n in Base.invokelatest(names, A; all = true) if startswith(string(n), "p") && occursin('_', string(n))]; by = string)
        f = Base.invokelatest(getglobal, A, n)
        f isa Function || continue
        m = only(methods(f))
        sig = TW.box_signature(m)
        q0 = length(T.records)
        fs = Base.invokelatest(TW.check_at_box, m)
        idx = index_records(T.records)
        r = nothing
        for x in Iterators.reverse(T.records)
            (x.owner === nothing && !x.constprop && x.mi.specTypes == sig) && (r = x; break)
        end
        opt = fs === nothing ? Tuple{Symbol,Int}[] : sort!([(u.kind, Int(u.line)) for u in fs])
        rec = r === nothing ? nothing : sort!(record_box_faults(r, idx, Base.get_world_counter()))
        recb = r === nothing ? nothing : sort!(unique!(record_box_faults(r, idx, Base.get_world_counter(); follow = true)))
        same = rec !== nothing && opt == rec
        fmt(v) = v === nothing ? "no record" : isempty(v) ? "none" : join(("$k@$l" for (k, l) in v), " ")
        say("  ", rpad(string(n), 18), " optimized: ", fmt(opt), "; record: ", fmt(rec), same ? "" : "   <- differs",
            "; record, callees followed (251's (b)): ", fmt(recb))
        tot!("reader 10", 1, same, recb !== nothing && !isempty(recb))
    end
    say("  records inferred on demand (an instance cached before the record was on): ", ONDEMAND[])
end

# a program with run-time sites in a session (readers 12 and 1): the registered rows' programs have none
const SESSION_PROGRAM = raw"""
module RT12
using TraitWorld
@trait_module
export g
struct Holder; data::AbstractVector; end
g(x::Int) = x + 1
g(x::Float64) = x + 2.0
hidden(x::Int) = x + 1                 # owner-only (not exported): a fact at any signature, two methods
hidden(x::Float64) = x + 2.0
@noinline mk(b::Bool) = Holder(b ? [1, 2] : [1.0, 2.0])
const TABLE = Any[1, 2.0]
function main(args::Vector{String})
    v = Any[1, 2.0]
    s = 0.0
    for x in v
        s += g(x)
        s += abs(x)
    end
    h = mk(isempty(args))
    s += sum(h.data)
    s += hidden(TABLE[1])
    return s
end
end
"""
# a program a closed build resolves by a set by use (an owner-only function at a value read from a `Vector{Any}`), which a
# session leaves to dispatch: the closed build branches over the types counted at the place (compiler §7.6)
const SESSION_PROGRAM_2 = raw"""
module RT12b
using TraitWorld
@trait_module
g(x::Int) = x + 1
g(x::Float64) = x + 2.0
function main(args::Vector{String})
    v = Any[1, 2.0, "x"]
    s = 0.0
    for x in v
        x isa String && continue
        s += g(x)
    end
    return s
end
end
"""
function run_session2()
    say("\n== a program a closed build resolves by a set by use (reader 4)")
    run_program((; id = "RT12b", way = "a set by use", package = "", program = SESSION_PROGRAM_2))
end
function run_session()
    say("\n== a program with run-time sites in a session (readers 12, 1 and 4)")
    r = (; id = "RT12", way = "a program with run-time sites", package = "", program = SESSION_PROGRAM)
    run_program(r)
end

# (review) calls whose constant's frame the build inlines, of functions that do not force constant propagation: a user's
# `@inline` helper at a constant flag (CP1), Base's `@inline ntuple(f, n)` at a constant `n` (CP2); and a user's
# `getproperty` method, which does force it (CP3). Each package's entry passes in the build: the dead branch is gone.
const CP_ROWS = [
 (id = "CP1", way = "an @inline helper at a constant flag; its other branch leaves a call to dispatch",
  package = raw"""
module CP_P1
using TraitWorld
@enforce_fully_typed @trait_module
export cp1
@inline pick1(k::Int, v::Vector{Any}) = k == 1 ? (v[2]::Float64) : Float64(v[1] + 1)
cp1(v::Vector{Any})::Float64 = pick1(1, v)
end
""",
  program = raw"""
module CP_Prog1
using TraitWorld
using ..CP_P1
main(args::Vector{String}) = CP_P1.cp1(Any[1, 2.0])
end
"""),
 (id = "CP2", way = "Base's @inline ntuple(f, n) at a constant n; its instance splats a Vector",
  package = raw"""
module CP_P2
using TraitWorld
@enforce_fully_typed @trait_module
export cp2
cp2(x::Float64)::Float64 = sum(ntuple(i -> x * i, 3))
end
""",
  program = raw"""
module CP_Prog2
using TraitWorld
using ..CP_P2
main(args::Vector{String}) = CP_P2.cp2(Float64(length(args)))
end
"""),
 (id = "CP3", way = "a user's getproperty with a branch that leaves a call to dispatch, at a constant name",
  package = raw"""
module CP_P3
using TraitWorld
@enforce_fully_typed @trait_module
export cp3, Rec3
struct Rec3; a::Float64; b::Vector{Any}; end
Base.getproperty(r::Rec3, s::Symbol) = s === :plus ? getfield(r, :a) + 1.0 : s === :first ? Float64(getfield(r, :b)[1] + 1) : getfield(r, s)
cp3(r::Rec3)::Float64 = r.plus
end
""",
  program = raw"""
module CP_Prog3
using TraitWorld
using ..CP_P3
main(args::Vector{String}) = CP_P3.cp3(CP_P3.Rec3(1.0, Any[1]))
end
"""),
 (id = "CP4", way = "a field set at a constant name on a struct of five field types (Base's setproperty!)",
  package = raw"""
module CP_P4
using TraitWorld
@enforce_fully_typed @trait_module
export set4!, M4
mutable struct M4; a::Float64; b::Int; c::String; d::Bool; e::Vector{Int}; end
set4!(r::M4, v::Int)::Float64 = (r.a = v; r.a)
end
""",
  program = raw"""
module CP_Prog4
using TraitWorld
using ..CP_P4
main(args::Vector{String}) = CP_P4.set4!(CP_P4.M4(0.0, 1, "s", true, Int[]), length(args))
end
"""),
]
function run_cprows()
    for r in CP_ROWS
        try
            run_row_nt(r)
        catch e
            say("  row ", r.id, " failed: ", first(sprint(showerror, e, catch_backtrace()), 1500))
        end
    end
end

# (review) ODECore's package check, the larger core, which E-596 did not run
function run_odecore()
    say("\n== ODECore's package check (the larger core)")
    T = tbl(); taps = TW._BOUNDARY_TAP[]::Vector{Any}
    @eval Main using ODECore
    M = Base.invokelatest(getglobal, Main, :ODECore)
    r0, t0 = length(T.runs), length(taps)
    rep = Base.invokelatest(TW.check_fully_typed, M; own = true)
    say("  check_fully_typed(ODECore): fully typed ", Base.invokelatest(isfullytyped, rep))
    analyse_runs("ODECore", r0, length(T.runs), t0, length(taps))
end

function run_tablecore()
    say("\n== TableCore's package check (the two cores' smaller one)")
    T = tbl(); taps = TW._BOUNDARY_TAP[]::Vector{Any}
    @eval Main using TraitTables
    M = Base.invokelatest(getglobal, Base.invokelatest(getglobal, Main, :TraitTables), :TableCore)
    r0, t0 = length(T.runs), length(taps)
    rep = Base.invokelatest(TW.check_fully_typed, M; own = true)
    say("  check_fully_typed(TableCore): fully typed ", Base.invokelatest(isfullytyped, rep))
    analyse_runs("TableCore", r0, length(T.runs), t0, length(taps))
end

# ---------------------------------------------------------------------------------------------------------------------

# the registered rows; then N2, X4, Z2 (rules 16, 13 and 14 of the boundary pass), added after the first run met one use
const ROWS = ["A1", "E", "X6", "Y4", "Z3", "Z5", "N9", "N12", "P1", "N2", "X4", "Z2"]
what = isempty(ARGS) ? "rows" : ARGS[1]
say("# E-597 probe (the revision's rules ", REV ? "on" : "off", "; rule 8 ", RULE8 ? (RULE8_TV ? "1" : "2") : "off", "; ambiguous targets ", AMB_TARGETS ? "kept" : "cut", "; both frames where neither is settled ", BOTH_UNSETTLED, ") ", what, CONSTFRAME ? " (variant: calls of a function that forces constant propagation read at the constant's frame)" : "", ": julia ", Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ",
    readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`), ", node ", gethostname(), ", load ",
    strip(read("/proc/loadavg", String)), ", threads ", Threads.nthreads())
record_on!()
if what == "rows"
    for id in (length(ARGS) > 1 ? ARGS[2:end] : ROWS)
        try
            run_row(id)
        catch e
            say("  row ", id, " failed: ", first(sprint(showerror, e, catch_backtrace()), 1500))
        end
    end
elseif what == "box"
    run_box()
elseif what == "tablecore"
    run_tablecore()
elseif what == "session"
    run_session()
elseif what == "session2"
    run_session2()
elseif what == "cprows"
    run_cprows()
elseif what == "odecore"
    run_odecore()
end
say("\n# totals")
for k in sort!(collect(keys(TOTALS))); say(rpad(k, 24), " ", TOTALS[k]); end
say("# records ", length(tbl().records), ", closed check runs ", length(tbl().runs))
