# Gate (W-192 FT-A3, move 3 step (a); compiler §3.4, §2.7): the record of each inferred call. Inference writes it into
# each code instance a check makes, and in a session into the code of a method in a fully typed mode (the mode value's
# `record`), never into other session code; its rows read each call by the rules on a call as written: a splat of
# unknown length is left to dispatch, of known length settled; `!==` a builtin; a call evaluated to a constant is the
# constant and reaches nothing; a call no method takes, or ambiguous where the lookup lists none, is "no method"; a
# call into which constants propagated is read at its constant's frame where that frame is settled below and the
# instance is not, and marked to be inlined; a call left to dispatch keeps its callee, argument types and each argument's
# reaching definition (an element of the container a loop iterates). And the mode value: one per interpreter, of four
# kinds. In a session a constant's frame without a record (Base's, in no fully typed mode) is read by its code's bits:
# a fully typed caller's call into it is marked to be inlined where that frame is settled and the instance is not.
const CC = Base.Compiler

# (1) the mode value
@assert CC.NativeInterpreter().mode === CC.SESSION "a session's interpreter runs in the session's mode"
@assert CC.NativeInterpreter(; plainrt = true).mode === CC.RETURN_TYPE "return_type's answers have their own mode"
@assert CC.SESSION.record === :fully_typed && CC.RETURN_TYPE.record === :none
let c = CC.ClosedCheck(nothing; package = true), p = CC.ClosedCheck(nothing)
    @assert c.mode.kind === :package && c.mode.methods_final === :own && c.mode.owner === c && c.mode.record === :every
    @assert p.mode.kind === :program && p.mode.members_final && p.mode.owner === p
    @assert CC.cache_owner(CC.NativeInterpreter(; closed = c)) === c
end

module G108
const sink = Ref{Any}(nothing)
splatv(v::Vector{Int}) = +(v...)
splatt(t::Tuple{Int,Int}) = +(t...)
notnothing(x::Int) = x !== nothing
two() = 1 + 1
callstwo() = two()
onlystr(s::String) = s
callsnomethod(x::Int) = onlystr(x)
amb(x::Integer, y) = 1
amb(x, y::Integer) = 2
callsamb(v::Vector{Integer}) = amb(v[1], v[2])     # (ambiguous at Integer, Integer)
@inline pick1(k::Int, v::Vector{Any}) = k == 1 ? (v[2]::Float64) : Float64(v[1] + 1)
cp1(v::Vector{Any}) = pick1(1, v)
function loop(v::Vector{Any})
    s = 0
    for x in v
        s += abs(x)
    end
    return s
end
end

instance(f, T, world = Base.get_world_counter()) =
    CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, world))::Core.MethodMatch)
# a program's check kept, so that its code (and its records) can be read before it is dropped
function checked(f, T)
    world = Base.get_world_counter()
    mi = instance(f, T, world)
    keep = CC.ClosedCheck(nothing)
    CC.closed_check(Any[mi], world, nothing; keep)
    recs = Dict{Any,Any}()
    for ci in keep.codes
        r = CC.call_record(ci)
        r === nothing || (recs[CC.get_ci_mi(ci).def.name] = r)
    end
    n = length(keep.codes)
    CC.closed_drop!(keep, world)
    return recs, n
end
rows(r) = [row for row in r.rows if row.flags & CC.CRF_NESTED == 0]
firstrow(r) = rows(r)[1]

# (2) every code instance a check makes carries a record
let (recs, n) = checked(G108.splatv, (Vector{Int},))
    @assert n > 0 && length(recs) > 0 "the check's code carries records"
    r = firstrow(recs[:splatv])
    @assert r.callee === Core._apply_iterate && r.kind === CC.CR_DYNAMIC "a splat of a Vector is left to dispatch (rule 1)"
end
let (recs, _) = checked(G108.splatt, (Tuple{Int,Int},))
    @assert CC.cr_settled(firstrow(recs[:splatt]).kind) "a splat of a tuple is settled (rule 1)"
end
let (recs, _) = checked(G108.notnothing, (Int,))
    @assert firstrow(recs[:notnothing]).kind === CC.CR_BUILTIN "`!==` at two arguments is a builtin (rule 2)"
end
let (recs, _) = checked(G108.callstwo, ())
    r = firstrow(recs[:callstwo])
    @assert r.kind === CC.CR_CONSTANT && isempty(r.targets) "a call evaluated to a constant reaches nothing (rule 3)"
end
let (recs, _) = checked(G108.callsnomethod, (Int,))
    r = firstrow(recs[:callsnomethod])
    @assert r.kind === CC.CR_NOMETHOD && r.flags & CC.CRF_RAISES != 0 && r.callee === G108.onlystr "no method, only raises, its callee kept"
end
let (recs, _) = checked(G108.callsamb, (Vector{Integer},))
    r = [row for row in rows(recs[:callsamb]) if row.callee === G108.amb][1]
    # (an ambiguous call where the lookup lists no method is "no method", compiler §2.7; one that lists the covering
    # method with the flag, at a value known by a set, is left to dispatch: rule 6, open issue 282, the corpus' U1, U9)
    @assert r.kind === CC.CR_NOMETHOD && r.flags & CC.CRF_RAISES != 0 && isempty(r.targets) "an ambiguous call with no method listed: no method: kind $(r.kind), flags $(r.flags), $(length(r.targets)) targets"
end
let (recs, _) = checked(G108.cp1, (Vector{Any},))
    r = firstrow(recs[:cp1])
    @assert r.flags & CC.CRF_INLINE != 0 "read at its constant's frame, settled where the instance is not: marked to be inlined"
    @assert any(t -> t isa CC.CallRecord && t.constframe, r.targets) "its target is the constant's frame's record"
end
let (recs, _) = checked(G108.loop, (Vector{Any},))
    dyn = [row for row in rows(recs[:loop]) if row.kind === CC.CR_DYNAMIC && row.callee === abs]
    @assert length(dyn) == 1 "abs at Any is left to dispatch"
    o = dyn[1].origin
    @assert o !== nothing && o[2][1] === :element && o[2][3] === Vector{Any} "its argument is an element of the Vector{Any} the loop iterates (F5)"
    @assert dyn[1].argtypes !== nothing && dyn[1].flags & CC.CRF_RETURNS != 0
end

# (3) in a session: the record for code in a fully typed mode, none for other code
eval(Base.pushmeta!(:(ft108(v::Vector{Any}) = G108.sink[] = v[1]), :fully_typed_warn))
plain108(v::Vector{Any}) = G108.sink[] = v[1]
precompile(ft108, (Vector{Any},)); precompile(plain108, (Vector{Any},))
code(f, T) = (mi = instance(f, T); ci = mi.cache; while ci.owner !== nothing; ci = ci.next; end; ci)
@assert CC.call_record(code(ft108, (Vector{Any},))) !== nothing "a method in a fully typed mode: its code carries a record"
@assert CC.call_record(code(plain108, (Vector{Any},))) === nothing "plain session code carries none"

# (4) in a session, Base's constant frame has no record (`ntuple` is in no fully typed mode): a fully typed caller's call
# `ntuple(f, 3)` is read at that frame by its code's bits, which say nothing lies below it, where its instance splats a
# Vector (a call left to dispatch below); the row is marked to be inlined, as the session's code inlines the settled
# frame (compiler §2.7; C-188 retired: the row was read at the instance, unmarked, a call left to dispatch below it)
eval(Base.pushmeta!(:(cp2_108(x::Float64) = sum(ntuple(i -> x * i, 3))), :fully_typed_warn))
precompile(cp2_108, (Float64,))
let r = CC.call_record(code(cp2_108, (Float64,)))
    @assert r !== nothing
    isnt(t) = (mi = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t isa CC.FrameBits ? t.mi : t;
               mi isa Core.MethodInstance && mi.def isa Method && mi.def.name === :ntuple)
    nt = [row for row in rows(r) if any(isnt, row.targets)]
    @assert length(nt) == 1 "one row calls ntuple"
    @assert any(t -> t isa CC.FrameBits, nt[1].targets) "read at its constant's frame, by the frame's bits"
    @assert nt[1].flags & CC.CRF_INLINE != 0 && nt[1].below & CC.CRB_DYNCALL == 0 "marked to be inlined, nothing left to dispatch below it"
end

println("n108_call_record: OK")
