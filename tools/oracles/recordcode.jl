# The record against the code, in a session (W-195a, E-632; compiler §2.7, §3.4): for each code instance with a record
# of each inferred call, every row the record calls settled has no dynamic call in the optimized code on a path that
# returns. The code is read itself, not its bits (`nortsite`, `nodyncall`): the session keeps every optimized code it
# makes after `RecordCode.keep_code!()` (`jl_set_type_infer_preserve_ir`), and the oracle reads that code.
#
# A dynamic call, on a path that returns (a block from which a `return` is reached), at a statement whose type is not
# `Union{}`:
#   - a generic call: a `:call` whose callee is no builtin or intrinsic (a function, a callable value, an unknown one);
#   - an `:invoke` of an instance with no code (a `MethodInstance` the session holds no code instance of);
#   - a builtin that dispatches when it runs: `_apply_iterate` of a function that is no builtin, or of an argument that
#     is no tuple, array or memory (the build's verifier's rule); `Core.invoke`, `_call_latest`, `invoke_in_world`.
# `Core.throw_methoderror` is a builtin: the rest of a split that raises is none.
#
# Each dynamic call is placed at the row of the code as written that makes it: the statement's outermost frame (its
# instance, its `pc`, through the code's debug info). A call inlined from a callee is placed at the caller's row of that
# callee. Then, in I1's direction (the record calls settled what the code dispatches):
#   - `settled`: every row at that `pc` is settled (a fact, a split, an operation, a declared function, a `Callable`, a
#     builtin, a constant) and none has a call left to dispatch below it (`CRB_DYNCALL`) where it returns;
#   - `raises`: the record names the call left to dispatch only on a path that raises (no row at the `pc` flagged
#     returning), while the code dispatches it on a path that returns: the record's answer misses it;
#   - `no row`: the record has no row at that `pc`;
#   - `below`: an `:invoke` on a path that returns, at a row the record calls settled with nothing below it, whose
#     target's code (kept, read as above, through its own `:invoke`s) dispatches on a path that returns.
# Not in I1's direction: a dynamic call at an operation's row (kind 3; compiler §2.7: "an operation's call on a value
# known by its trait" is no fault): counted apart, as `operation`. No other class excuses a line: each is listed; the
# file of known exceptions (`known.txt`) names the issue of each line it accepts.
# The other direction (a row the record leaves to dispatch where the code dispatches nothing) is counted per kind.
#     include("recordcode.jl"); RecordCode.keep_code!(); <the workload>; RecordCode.scan(io, case)
module RecordCode
const CC = Base.Compiler

# the one class that excuses a call: an operation's (kind 3, compiler §2.7)
excused(r) = r.kind == CR_OPERATION

# the kinds and flags of the record (compiler §3.4; `Compiler/src/callrecord.jl`)
const CR_SPLIT = 0x02; const CR_OPERATION = 0x03; const CR_CONSTANT = 0x07
const CR_RTSITE = 0x08; const CR_DYNAMIC = 0x09; const CR_NOMETHOD = 0x0a
const CRF_RETURNS = 0x0001; const CRF_RAISES = 0x0002; const CRF_NESTED = 0x0080; const CRF_UNDECIDED = 0x8000
const CRB_DYNCALL = 0x02
settled(k::UInt8) = k <= CR_CONSTANT
const KIND = Dict(0x01 => "fact", 0x02 => "split", 0x03 => "operation", 0x04 => "declared", 0x05 => "callable",
                  0x06 => "builtin", 0x07 => "constant", 0x08 => "rtsite", 0x09 => "dynamic", 0x0a => "nomethod")

"From now on the session keeps the optimized code of every code instance it makes (Julia discards it otherwise)."
keep_code!() = ccall(:jl_set_type_infer_preserve_ir, Cvoid, (Int8,), 1)

# the optimized code a code instance keeps, or `nothing`
function kept_code(ci::Core.CodeInstance)
    src = @atomic :monotonic ci.inferred
    src isa String && (src = try Base._uncompressed_ir(ci, src) catch; nothing end)
    return src isa Core.CodeInfo ? src : nothing
end

# the frames of a statement of optimized code, outermost first: (instance, its pc in its code as written)
function frames(di, pc::Int)
    out = Tuple{Any,Int}[]
    depth = 0
    while di !== nothing && depth < 64
        depth += 1
        loc = CC.getdebugidx(di, pc)
        push!(out, (di.def, Int(loc[1])))
        loc[2] == 0 && break
        di = di.edges[Int(loc[2])]
        pc = Int(loc[3])
    end
    return out
end

# the blocks from which a `return` of a value is reached
function returning_blocks(src::Core.CodeInfo)
    cfg = CC.compute_basic_blocks(src.code)
    blocks = cfg.blocks
    normal = falses(length(blocks))
    work = Int[]
    for b in 1:length(blocks)
        t = src.code[last(blocks[b].stmts)]
        (t isa Core.ReturnNode && isdefined(t, :val)) && (normal[b] = true; push!(work, b))
    end
    while !isempty(work)
        b = pop!(work)
        for p in blocks[b].preds
            (p >= 1 && !normal[p]) && (normal[p] = true; push!(work, p))
        end
    end
    return blocks, normal
end

# an argument's type: the instance's signature (the kept code's slot types are not reliable), else `argextype`
const SIG = Ref{Any}(nothing)
function argtype(src, sptypes, @nospecialize(a))
    if a isa Core.Argument && SIG[] isa DataType
        ps = (SIG[]::DataType).parameters
        n = a.n
        if n <= length(ps)
            p = ps[n]
            return p isa Core.TypeofVararg ? (n == length(ps) ? Tuple : Any) : p
        end
    end
    return CC.argextype(a, src, sptypes)
end
singleton(src, sptypes, @nospecialize(a)) = (try CC.singleton_type(argtype(src, sptypes, a)) catch; nothing end)
widetype(src, sptypes, @nospecialize(a)) = (try CC.widenconst(argtype(src, sptypes, a)) catch; Any end)
setsig!(mi::Core.MethodInstance) = (SIG[] = Base.unwrap_unionall(mi.specTypes); nothing)
# the oracle's own code (this file, session.jl), which a session records too
const HERE = @__DIR__
# (and Base's code specialized for it: a closure or a type of this module in the instance's signature)
own(mi::Core.MethodInstance) = mi.def isa Method && (startswith(string(mi.def.file), HERE) || occursin("RecordCode", typetext(mi.specTypes)))
# (Base prints no `NamedTuple` type whose field names a variable of the engine's: `eltype`'s parameter is unbound there)
typetext(@nospecialize(T)) = try string(T) catch; "" end
const DYN_BUILTINS = (Core.invoke, Core._call_latest, Core.invoke_in_world)

# what a statement of optimized code is: (:dynamic, why), (:invoke, code instance), or nothing
function classify(src::Core.CodeInfo, sptypes, i::Int)
    st = src.code[i]
    Meta.isexpr(st, :(=)) && (st = st.args[2])
    st isa Expr || return nothing
    if st.head === :invoke
        t = st.args[1]
        t isa Core.CodeInstance && return (:invoke, t)
        if t isa Core.MethodInstance
            has = isdefined(t, :cache) && any_code(t)
            return has ? nothing : (:dynamic, "an invoke of an instance with no code")
        end
        return nothing
    end
    st.head === :call || return nothing
    isempty(st.args) && return nothing
    f = singleton(src, sptypes, st.args[1])
    if f === nothing
        T = widetype(src, sptypes, st.args[1])
        (T <: Core.Builtin || T <: Core.IntrinsicFunction) && T !== Union{} &&
            (isconcretetype(T) ? (return nothing) : (return (:dynamic, "a call of an unknown builtin")))
        return (:dynamic, string("a call of an unknown function (", T, ")"))
    end
    f isa Core.IntrinsicFunction && return nothing
    if f isa Core.Builtin
        if f === Core._apply_iterate
            length(st.args) >= 3 || return (:dynamic, "_apply_iterate")
            g = singleton(src, sptypes, st.args[3])
            if !(g isa Core.Builtin) || any(h -> h === g, DYN_BUILTINS)
                return (:dynamic, string("_apply_iterate of ", g === nothing ? widetype(src, sptypes, st.args[3]) : name(g)))
            end
            for j in 4:length(st.args)
                T = widetype(src, sptypes, st.args[j])
                T <: Union{Core.SimpleVector, GenericMemory, Array, Tuple, NamedTuple} ||
                    return (:dynamic, string("_apply_iterate of ", name(g), " at an argument ", T))
            end
            return nothing
        end
        any(h -> h === f, DYN_BUILTINS) && return (:dynamic, string(name(f)))
        return nothing
    end
    return (:dynamic, string("a generic call of ", name(f)))
end
function any_code(mi::Core.MethodInstance)
    ci = mi.cache
    while true
        (ci.owner === nothing && ci.max_world == typemax(UInt)) && return true
        isdefined(ci, :next) || return false
        ci = ci.next
    end
end
name(@nospecialize(f)) = (f isa Function || f isa Type) ? string(try nameof(f) catch; f end) : string(typeof(f))
stmtstr(src, i) = first(replace(string(src.code[i]), "\n" => " ", "\t" => " "), 160)
# the argument types of a call or an invoke, as the optimized code has them
function argtypestr(src, sptypes, i)
    st = src.code[i]
    Meta.isexpr(st, :(=)) && (st = st.args[2])
    st isa Expr || return "-"
    args = st.head === :invoke ? st.args[2:end] : st.args
    return string("(", join((string("::", widetype(src, sptypes, a)) for a in args), ", "), ")")
end
# the targets of the rows, against the code instance an invoke names, and that instance's bits
function targetstr(rows, t::Core.CodeInstance)
    mi = CC.get_ci_mi(t)
    named = any(r -> any(x -> x === t || x === mi || (x isa Core.CodeInstance && CC.get_ci_mi(x) === mi), r.targets), rows)
    e = CC.decode_effects(t.ipo_purity_bits)
    ns = mi.def isa Method && (mi.def::Method).nospecialize != 0
    return string("the invoked code is a row's target: ", named, "; its method has @nospecialize: ", ns, "; its bits nortsite ",
                  CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e))
end
instr(@nospecialize(mi)) = mi isa Core.MethodInstance ? first(replace(typetext(mi), "\n" => " ", "\t" => " "), 220) : string(mi)
methname(@nospecialize(mi)) = (mi isa Core.MethodInstance && mi.def isa Method) ? string(mi.def.module, ".", mi.def.name) : "?"

rowstr(r) = string(r.pc, ":", get(KIND, r.kind, string(r.kind)), "/", string(r.flags; base = 16), "/", r.below,
                   r.flags & CRF_UNDECIDED != 0 ? "/undecided" : "")

# whether a code instance's kept code dispatches on a path that returns, in it or through its `:invoke`s: `nothing`,
# or (code instance, statement, why); `missing` where its code is not kept. A cycle's members are read once.
mutable struct Below
    memo::IdDict{Any,Any}
    unread::Int
end
Below() = Below(IdDict{Any,Any}(), 0)
function dispatches(B::Below, ci::Core.CodeInstance)
    haskey(B.memo, ci) && return B.memo[ci]
    B.memo[ci] = nothing                    # (a cycle: its members' own calls are found at each)
    src = kept_code(ci)
    if src === nothing
        B.memo[ci] = CC.use_const_api(ci) ? nothing : missing
        B.memo[ci] === missing && (B.unread += 1)
        return B.memo[ci]
    end
    mi = CC.get_ci_mi(ci)
    rec = CC.call_record(ci)
    sptypes = CC.sptypes_from_meth_instance(mi)
    setsig!(mi)
    blocks, normal = returning_blocks(src)
    types = src.ssavaluetypes
    found = nothing
    for b in 1:length(blocks)
        normal[b] || continue
        for i in blocks[b].stmts
            (types isa Vector && types[i] === Union{}) && continue
            c = classify(src, sptypes, i)
            c === nothing && continue
            if c[1] === :dynamic
                # (an operation's call is no fault, compiler §2.7: where the record names it so)
                if rec !== nothing
                    pc0 = frames(src.debuginfo, i)[1][2]
                    rows = [r for r in rec.rows if r.pc == pc0]
                    (!isempty(rows) && all(excused, rows)) && continue
                end
                found = (ci, i, c[2], stmtstr(src, i)); break
            else
                d = dispatches(B, c[2]::Core.CodeInstance)
                setsig!(mi)
                (d === nothing || d === missing) && continue
                found = d; break
            end
        end
        found === nothing || break
    end
    B.memo[ci] = found
    return found
end

# the counts of one scan, by class
const COUNTS = Dict{String,Int}()
count!(k) = (COUNTS[k] = get(COUNTS, k, 0) + 1)

"""
    check(io, case, ci, rec, src, B)

One code instance's record against its kept code: a line per dynamic call in I1's direction, the counts of the rest.
"""
function check(io::IO, case::String, ci::Core.CodeInstance, rec, src::Core.CodeInfo, B::Below)
    mi = CC.get_ci_mi(ci)
    sptypes = CC.sptypes_from_meth_instance(mi)
    setsig!(mi)
    blocks, normal = returning_blocks(src)
    types = src.ssavaluetypes
    named = Set{Int}()                       # the pcs at which the code dispatches (the other direction)
    for b in 1:length(blocks)
        normal[b] || continue
        for i in blocks[b].stmts
            (types isa Vector && types[i] === Union{}) && continue
            c = classify(src, sptypes, i)
            c === nothing && continue
            fr = frames(src.debuginfo, i)
            pc0 = fr[1][2]
            rows = [r for r in rec.rows if r.pc == pc0]
            if c[1] === :dynamic
                push!(named, pc0)
                count!("dynamic calls")
                if !isempty(rows) && all(excused, rows)
                    count!("operation (compiler §2.7: no fault)"); continue
                end
                cls = if isempty(rows)
                    "no row"
                elseif any(r -> !settled(r.kind) && r.flags & CRF_RETURNS != 0 && r.flags & CRF_RAISES == 0, rows) ||
                       any(r -> settled(r.kind) && r.below & CRB_DYNCALL != 0 && r.flags & CRF_RETURNS != 0, rows)
                    count!("named"); continue
                elseif any(r -> !settled(r.kind) || r.below & CRB_DYNCALL != 0, rows)
                    "raises"
                else
                    "settled"
                end
                count!("I1 " * cls)
                println(io, join(("record-a", case, "I1", cls, methname(mi), instr(mi), pc0, string(c[2], " ", argtypestr(src, sptypes, i)), stmtstr(src, i),
                                  join(map(rowstr, rows), " "), length(fr) > 1 ? string("inlined from ", instr(fr[end][1])) : "-"), "\t"))
            else
                # an invoke at a row the record calls settled with nothing below: the target's code
                isempty(rows) && continue
                any(r -> !settled(r.kind) || r.below & CRB_DYNCALL != 0, rows) && continue
                all(excused, rows) && continue
                d = dispatches(B, c[2]::Core.CodeInstance)
                setsig!(mi)
                d === missing && (count!("invokes whose target's code is not kept"); continue)
                d === nothing && continue
                (wci, wi, why, wst) = d
                count!("I1 below")
                println(io, join(("record-a", case, "I1", "below", methname(mi), instr(mi), pc0, why, stmtstr(src, i),
                                  join(map(rowstr, rows), " "),
                                  string(targetstr(rows, c[2]::Core.CodeInstance), length(fr) > 1 ? string("; inlined from ", instr(fr[end][1])) : "",
                                         "; dispatches in ", instr(CC.get_ci_mi(wci)), " at ", wi, ": ", wst)), "\t"))
            end
        end
    end
    # the other direction: a row left to dispatch on a path that returns, at a pc where the code dispatches nothing
    for r in rec.rows
        (r.flags & CRF_NESTED == 0 && r.flags & CRF_RETURNS != 0 && r.flags & CRF_RAISES == 0) || continue
        (r.kind == CR_DYNAMIC || r.kind == CR_RTSITE) || continue
        r.pc in named && continue
        count!(string("other direction: ", KIND[r.kind], " where the code dispatches nothing"))
    end
    return nothing
end

"""
    scan(io, case; owners = (nothing,)) -> counts

Every code instance of the session (its owner `nothing`) with a record, valid in the latest world: its record against
its kept code. A line per dynamic call in I1's direction (`record-a`), then `record-a-counts` with the counts.
"""
function scan(io::IO, case::String)
    empty!(COUNTS)
    B = Below()
    n = 0; nrec = 0; nread = 0
    seen = IdSet{Any}()
    Base.visit(Core.methodtable) do m
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance || continue
            isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                if ci.owner === nothing && ci.max_world == typemax(UInt) && !(ci in seen)
                    push!(seen, ci); n += 1
                    rec = CC.call_record(ci)
                    if rec !== nothing && own(mi)
                        count!("the oracle's own code (not read)")
                    elseif rec !== nothing && !rec.constframe
                        nrec += 1
                        src = kept_code(ci)
                        if src === nothing
                            CC.use_const_api(ci) || count!("records whose code is not kept")
                        else
                            nread += 1
                            try
                                check(io, case, ci, rec, src, B)
                            catch e
                                count!("errors of the oracle")
                                println(io, join(("record-a-error", case, instr(mi), first(sprint(showerror, e), 300)), "\t"))
                            end
                        end
                    end
                end
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    COUNTS["code instances"] = n; COUNTS["with a record"] = nrec; COUNTS["read"] = nread
    COUNTS["targets whose code is not kept"] = B.unread
    println(io, join(("record-a-counts", case, join((string(k, "=", v) for (k, v) in sort!(collect(COUNTS); by = first)), "; ")), "\t"))
    flush(io)
    return copy(COUNTS)
end

end # module RecordCode
